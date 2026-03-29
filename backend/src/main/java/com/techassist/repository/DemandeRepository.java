package com.techassist.repository;

import com.techassist.model.Demande;
import com.techassist.model.Utilisateur;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.UUID;

@Repository
public interface DemandeRepository extends JpaRepository<Demande, UUID> {
    List<Demande> findByClientOrderByDateCreationDesc(Utilisateur client);
    List<Demande> findByStatutOrderByDateCreationDesc(Demande.Statut statut);
    long countByStatut(Demande.Statut statut);
}
