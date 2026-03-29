package com.techassist.dto;

import jakarta.validation.constraints.*;

public record RegisterRequest(
        @NotBlank String nom,
        @NotBlank String prenom,
        @Email @NotBlank String email,
        @NotBlank @Size(min = 6) String motDePasse,
        String telephone,
        String adresse
) {}
