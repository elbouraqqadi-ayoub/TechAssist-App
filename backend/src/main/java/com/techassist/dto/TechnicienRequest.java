package com.techassist.dto;

import jakarta.validation.constraints.*;

import java.math.BigDecimal;

public record TechnicienRequest(
        @NotBlank String nom,
        @NotBlank String prenom,
        @Email @NotBlank String email,
        @NotBlank @Size(min = 6) String motDePasse,
        String telephone,
        String[] specialites,
        BigDecimal tarifHoraire
) {}
