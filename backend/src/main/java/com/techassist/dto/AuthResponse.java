package com.techassist.dto;

public record AuthResponse(
        String token,
        String role,
        String email,
        String nom,
        String prenom
) {}
