package com.techassist.dto;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.UUID;

public record DemandeResponse(
        UUID id,
        String statut,
        String categorie,
        String description,
        String adresseIntervention,
        Double latitude,
        Double longitude,
        boolean urgence,
        BigDecimal montant,
        LocalDateTime dateCreation,
        LocalDateTime dateAcceptation,
        LocalDateTime dateFin,
        ClientInfo client,
        TechnicienInfo technicien
) {
    public record ClientInfo(UUID id, String nom, String prenom, String email) {}

    public record TechnicienInfo(UUID id, String nom, String prenom, BigDecimal noteMoyenne) {}
}
