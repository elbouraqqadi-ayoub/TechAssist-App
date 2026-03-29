package com.techassist.service;

import com.techassist.dto.*;
import com.techassist.model.Utilisateur;
import com.techassist.repository.UtilisateurRepository;
import com.techassist.security.JwtUtil;
import lombok.RequiredArgsConstructor;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
public class AuthService {

    private final UtilisateurRepository utilisateurRepository;
    private final BCryptPasswordEncoder passwordEncoder;
    private final JwtUtil jwtUtil;

    public AuthResponse register(RegisterRequest req) {
        if (utilisateurRepository.existsByEmail(req.email())) {
            throw new RuntimeException("Email déjà utilisé : " + req.email());
        }

        Utilisateur user = Utilisateur.builder()
                .nom(req.nom())
                .prenom(req.prenom())
                .email(req.email())
                .motDePasse(passwordEncoder.encode(req.motDePasse()))
                .role(Utilisateur.Role.CLIENT)
                .telephone(req.telephone())
                .adresse(req.adresse())
                .build();

        utilisateurRepository.save(user);
        String token = jwtUtil.generateToken(user.getEmail(), user.getRole().name());
        return new AuthResponse(token, user.getRole().name(), user.getEmail(), user.getNom(), user.getPrenom());
    }

    public AuthResponse login(LoginRequest req) {
        Utilisateur user = utilisateurRepository.findByEmail(req.email())
                .orElseThrow(() -> new RuntimeException("Email ou mot de passe incorrect"));

        if (!user.isActif()) {
            throw new RuntimeException("Compte suspendu. Contactez l'administrateur.");
        }

        if (!passwordEncoder.matches(req.motDePasse(), user.getMotDePasse())) {
            throw new RuntimeException("Email ou mot de passe incorrect");
        }

        String token = jwtUtil.generateToken(user.getEmail(), user.getRole().name());
        return new AuthResponse(token, user.getRole().name(), user.getEmail(), user.getNom(), user.getPrenom());
    }

    public UserProfileResponse getCurrentUser(String authHeader) {
        String token = authHeader.replace("Bearer ", "");
        String email = jwtUtil.extractEmail(token);
        Utilisateur user = utilisateurRepository.findByEmail(email)
                .orElseThrow(() -> new RuntimeException("Utilisateur non trouvé"));

        return new UserProfileResponse(
                user.getId(), user.getNom(), user.getPrenom(), user.getEmail(),
                user.getTelephone(), user.getAdresse(), user.getRole().name(), user.getDateInscription()
        );
    }
}
