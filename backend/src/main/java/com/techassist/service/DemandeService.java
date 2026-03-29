package com.techassist.service;

import com.techassist.dto.*;
import com.techassist.model.*;
import com.techassist.repository.*;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.List;
import java.util.UUID;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
@Transactional
public class DemandeService {

    private final DemandeRepository demandeRepository;
    private final UtilisateurRepository utilisateurRepository;
    private final TechnicienRepository technicienRepository;
    private final EvaluationRepository evaluationRepository;
    private final NotificationService notificationService;

    public DemandeResponse creer(DemandeRequest req, String email) {
        Utilisateur client = utilisateurRepository.findByEmail(email)
                .orElseThrow(() -> new RuntimeException("Client non trouvé"));

        Demande demande = Demande.builder()
                .client(client)
                .categorie(req.categorie())
                .description(req.description())
                .adresseIntervention(req.adresseIntervention())
                .latitude(req.latitude())
                .longitude(req.longitude())
                .urgence(req.urgence())
                .montant(req.montant())
                .statut(Demande.Statut.CREEE)
                .build();

        demande = demandeRepository.save(demande);

        // Notifier les techniciens disponibles
        List<Technicien> techniciens = technicienRepository.findByDisponibleTrue();
        for (Technicien t : techniciens) {
            if (t.getFcmToken() != null) {
                notificationService.notifierNouvelledemande(t.getFcmToken(), demande.getId());
            }
        }

        demande.setStatut(Demande.Statut.NOTIFIEE);
        demandeRepository.save(demande);

        return toResponse(demande);
    }

    public List<DemandeResponse> listerParClient(String email) {
        Utilisateur client = utilisateurRepository.findByEmail(email)
                .orElseThrow(() -> new RuntimeException("Client non trouvé"));
        return demandeRepository.findByClientOrderByDateCreationDesc(client)
                .stream().map(this::toResponse).collect(Collectors.toList());
    }

    public DemandeResponse detail(UUID id) {
        return toResponse(findById(id));
    }

    public DemandeResponse accepter(UUID id, String emailTechnicien) {
        Demande demande = findById(id);
        if (demande.getStatut() != Demande.Statut.NOTIFIEE && demande.getStatut() != Demande.Statut.CREEE) {
            throw new RuntimeException("La demande n'est plus disponible.");
        }

        Utilisateur userTech = utilisateurRepository.findByEmail(emailTechnicien)
                .orElseThrow(() -> new RuntimeException("Technicien non trouvé"));
        Technicien technicien = technicienRepository.findById(userTech.getId())
                .orElseThrow(() -> new RuntimeException("Profil technicien non trouvé"));

        demande.setTechnicien(technicien);
        demande.setStatut(Demande.Statut.ACCEPTEE);
        demande.setDateAcceptation(LocalDateTime.now());

        // Notifier le client
        if (demande.getClient().getTelephone() != null) {
            notificationService.envoyerNotification(
                    demande.getClient().getTelephone(),
                    "Demande acceptée !",
                    "Un technicien a accepté votre demande et arrive bientôt."
            );
        }

        return toResponse(demandeRepository.save(demande));
    }

    public DemandeResponse changerStatut(UUID id, String statutStr) {
        Demande demande = findById(id);
        Demande.Statut nouveauStatut = Demande.Statut.valueOf(statutStr);
        demande.setStatut(nouveauStatut);
        if (nouveauStatut == Demande.Statut.REALISEE) {
            demande.setDateFin(LocalDateTime.now());
        }
        return toResponse(demandeRepository.save(demande));
    }

    public DemandeResponse confirmer(UUID id) {
        Demande demande = findById(id);
        demande.setStatut(Demande.Statut.CONFIRMEE);
        return toResponse(demandeRepository.save(demande));
    }

    public void evaluer(UUID id, EvaluationRequest req) {
        Demande demande = findById(id);
        if (demande.getStatut() != Demande.Statut.CONFIRMEE) {
            throw new RuntimeException("La demande doit être confirmée avant évaluation.");
        }

        Evaluation eval = Evaluation.builder()
                .demande(demande)
                .note(req.note())
                .commentaire(req.commentaire())
                .build();
        evaluationRepository.save(eval);

        // Mettre à jour la note du technicien
        if (demande.getTechnicien() != null) {
            UUID techId = demande.getTechnicien().getId();
            Double moyenne = evaluationRepository.findAverageNoteByTechnicienId(techId);
            long nbAvis = evaluationRepository.countByTechnicienId(techId);
            Technicien tech = demande.getTechnicien();
            tech.setNoteMoyenne(java.math.BigDecimal.valueOf(moyenne != null ? moyenne : 0));
            tech.setNombreAvis((int) nbAvis);
            technicienRepository.save(tech);
        }

        demande.setStatut(Demande.Statut.EVALUEE);
        demandeRepository.save(demande);
    }

    private Demande findById(UUID id) {
        return demandeRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Demande non trouvée : " + id));
    }

    private DemandeResponse toResponse(Demande d) {
        DemandeResponse.ClientInfo clientInfo = new DemandeResponse.ClientInfo(
                d.getClient().getId(), d.getClient().getNom(),
                d.getClient().getPrenom(), d.getClient().getEmail()
        );
        DemandeResponse.TechnicienInfo techInfo = null;
        if (d.getTechnicien() != null) {
            Utilisateur u = d.getTechnicien().getUtilisateur();
            techInfo = new DemandeResponse.TechnicienInfo(
                    d.getTechnicien().getId(), u.getNom(), u.getPrenom(),
                    d.getTechnicien().getNoteMoyenne()
            );
        }
        return new DemandeResponse(
                d.getId(), d.getStatut().name(), d.getCategorie(), d.getDescription(),
                d.getAdresseIntervention(), d.getLatitude(), d.getLongitude(),
                d.isUrgence(), d.getMontant(), d.getDateCreation(),
                d.getDateAcceptation(), d.getDateFin(), clientInfo, techInfo
        );
    }
}
