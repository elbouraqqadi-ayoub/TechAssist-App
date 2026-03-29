package com.techassist.service;

import com.techassist.dto.*;
import com.techassist.model.*;
import com.techassist.repository.*;
import lombok.RequiredArgsConstructor;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.util.List;
import java.util.UUID;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
@Transactional
public class AdminService {

    private final UtilisateurRepository utilisateurRepository;
    private final TechnicienRepository technicienRepository;
    private final DemandeRepository demandeRepository;
    private final PaiementRepository paiementRepository;
    private final BCryptPasswordEncoder passwordEncoder;

    public TechnicienResponse creerTechnicien(TechnicienRequest req) {
        if (utilisateurRepository.existsByEmail(req.email())) {
            throw new RuntimeException("Email déjà utilisé : " + req.email());
        }

        Utilisateur user = Utilisateur.builder()
                .nom(req.nom())
                .prenom(req.prenom())
                .email(req.email())
                .motDePasse(passwordEncoder.encode(req.motDePasse()))
                .role(Utilisateur.Role.TECHNICIEN)
                .telephone(req.telephone())
                .build();
        user = utilisateurRepository.save(user);

        Technicien technicien = Technicien.builder()
                .utilisateur(user)
                .specialites(req.specialites())
                .tarifHoraire(req.tarifHoraire())
                .build();
        technicien = technicienRepository.save(technicien);

        return toTechnicienResponse(technicien);
    }

    public List<TechnicienResponse> listerTechniciens() {
        return technicienRepository.findAll()
                .stream().map(this::toTechnicienResponse).collect(Collectors.toList());
    }

    public TechnicienResponse modifierTechnicien(UUID id, TechnicienRequest req) {
        Technicien tech = technicienRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Technicien non trouvé"));

        Utilisateur user = tech.getUtilisateur();
        user.setNom(req.nom());
        user.setPrenom(req.prenom());
        user.setTelephone(req.telephone());
        if (req.motDePasse() != null && !req.motDePasse().isBlank()) {
            user.setMotDePasse(passwordEncoder.encode(req.motDePasse()));
        }
        utilisateurRepository.save(user);

        tech.setSpecialites(req.specialites());
        tech.setTarifHoraire(req.tarifHoraire());
        return toTechnicienResponse(technicienRepository.save(tech));
    }

    public void supprimerTechnicien(UUID id) {
        Technicien tech = technicienRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Technicien non trouvé"));
        tech.getUtilisateur().setActif(false);
        utilisateurRepository.save(tech.getUtilisateur());
    }

    public List<UserProfileResponse> listerClients() {
        return utilisateurRepository.findAll().stream()
                .filter(u -> u.getRole() == Utilisateur.Role.CLIENT)
                .map(u -> new UserProfileResponse(
                        u.getId(), u.getNom(), u.getPrenom(), u.getEmail(),
                        u.getTelephone(), u.getAdresse(), u.getRole().name(), u.getDateInscription()
                )).collect(Collectors.toList());
    }

    public DashboardResponse getDashboard() {
        long totalDemandes = demandeRepository.count();
        long demandesEnCours = demandeRepository.countByStatut(Demande.Statut.EN_COURS)
                + demandeRepository.countByStatut(Demande.Statut.ACCEPTEE);
        long demandesCloses = demandeRepository.countByStatut(Demande.Statut.CLOTUREE)
                + demandeRepository.countByStatut(Demande.Statut.EVALUEE);
        long totalClients = utilisateurRepository.findAll().stream()
                .filter(u -> u.getRole() == Utilisateur.Role.CLIENT).count();
        long totalTechniciens = technicienRepository.count();
        BigDecimal ca = paiementRepository.sumMontantCapture();

        // Calcul taux satisfaction (moyenne générale des évaluations)
        double tauxSatisfaction = 0;
        List<Technicien> techniciens = technicienRepository.findAll();
        if (!techniciens.isEmpty()) {
            tauxSatisfaction = techniciens.stream()
                    .mapToDouble(t -> t.getNoteMoyenne().doubleValue())
                    .average().orElse(0);
        }

        return new DashboardResponse(
                totalDemandes, demandesEnCours, demandesCloses,
                totalClients, totalTechniciens, ca, tauxSatisfaction
        );
    }

    private TechnicienResponse toTechnicienResponse(Technicien t) {
        Utilisateur u = t.getUtilisateur();
        return new TechnicienResponse(
                t.getId(), u.getNom(), u.getPrenom(), u.getEmail(), u.getTelephone(),
                t.getSpecialites(), t.getNoteMoyenne(), t.getNombreAvis(),
                t.getTarifHoraire(), t.getDisponible()
        );
    }
}
