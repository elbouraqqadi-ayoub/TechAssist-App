package com.techassist.dto;

import java.time.LocalDateTime;
import java.util.UUID;

public record UserProfileResponse(
        UUID id,
        String nom,
        String prenom,
        String email,
        String telephone,
        String adresse,
        String role,
        LocalDateTime dateInscription
) {}
