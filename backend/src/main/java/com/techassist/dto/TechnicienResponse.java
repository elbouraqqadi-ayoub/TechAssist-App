package com.techassist.dto;

import java.math.BigDecimal;
import java.util.UUID;

public record TechnicienResponse(
        UUID id,
        String nom,
        String prenom,
        String email,
        String telephone,
        String[] specialites,
        BigDecimal noteMoyenne,
        Integer nombreAvis,
        BigDecimal tarifHoraire,
        Boolean disponible
) {}
