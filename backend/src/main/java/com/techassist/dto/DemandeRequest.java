package com.techassist.dto;

import jakarta.validation.constraints.*;

import java.math.BigDecimal;

public record DemandeRequest(
        @NotBlank String categorie,
        @NotBlank String description,
        @NotBlank String adresseIntervention,
        Double latitude,
        Double longitude,
        boolean urgence,
        BigDecimal montant
) {}
