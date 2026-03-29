package com.techassist.controller;

import com.techassist.dto.*;
import com.techassist.service.*;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

// ==================== AUTH ====================

@RestController
@RequestMapping("/api/auth")
@RequiredArgsConstructor
class AuthController {

    private final AuthService authService;

    @PostMapping("/register")
    public ResponseEntity<AuthResponse> register(@Valid @RequestBody RegisterRequest req) {
        return ResponseEntity.ok(authService.register(req));
    }

    @PostMapping("/login")
    public ResponseEntity<AuthResponse> login(@Valid @RequestBody LoginRequest req) {
        return ResponseEntity.ok(authService.login(req));
    }

    @GetMapping("/me")
    public ResponseEntity<UserProfileResponse> getMe(@RequestHeader("Authorization") String authHeader) {
        return ResponseEntity.ok(authService.getCurrentUser(authHeader));
    }
}

// ==================== DEMANDE ====================

@RestController
@RequestMapping("/api/demandes")
@RequiredArgsConstructor
class DemandeController {

    private final DemandeService demandeService;

    @PostMapping
    public ResponseEntity<DemandeResponse> creer(
            @Valid @RequestBody DemandeRequest req,
            @AuthenticationPrincipal UserDetails user) {
        return ResponseEntity.ok(demandeService.creer(req, user.getUsername()));
    }

    @GetMapping
    public ResponseEntity<List<DemandeResponse>> lister(@AuthenticationPrincipal UserDetails user) {
        return ResponseEntity.ok(demandeService.listerParClient(user.getUsername()));
    }

    @GetMapping("/{id}")
    public ResponseEntity<DemandeResponse> detail(@PathVariable UUID id) {
        return ResponseEntity.ok(demandeService.detail(id));
    }

    @PatchMapping("/{id}/accepter")
    public ResponseEntity<DemandeResponse> accepter(@PathVariable UUID id,
                                                     @AuthenticationPrincipal UserDetails user) {
        return ResponseEntity.ok(demandeService.accepter(id, user.getUsername()));
    }

    @PatchMapping("/{id}/demarrer")
    public ResponseEntity<DemandeResponse> demarrer(@PathVariable UUID id) {
        return ResponseEntity.ok(demandeService.changerStatut(id, "EN_COURS"));
    }

    @PatchMapping("/{id}/terminer")
    public ResponseEntity<DemandeResponse> terminer(@PathVariable UUID id) {
        return ResponseEntity.ok(demandeService.changerStatut(id, "REALISEE"));
    }

    @PatchMapping("/{id}/confirmer")
    public ResponseEntity<DemandeResponse> confirmer(@PathVariable UUID id) {
        return ResponseEntity.ok(demandeService.confirmer(id));
    }

    @PostMapping("/{id}/evaluation")
    public ResponseEntity<Void> evaluer(@PathVariable UUID id,
                                        @Valid @RequestBody EvaluationRequest req) {
        demandeService.evaluer(id, req);
        return ResponseEntity.ok().build();
    }
}

// ==================== PAIEMENT ====================

@RestController
@RequestMapping("/api/paiements")
@RequiredArgsConstructor
class PaiementController {

    private final PaiementService paiementService;

    @PostMapping("/intent")
    public ResponseEntity<PaiementIntentResponse> creerIntent(
            @RequestBody PaiementIntentRequest req) {
        return ResponseEntity.ok(paiementService.creerIntent(req));
    }

    @PostMapping("/webhook")
    public ResponseEntity<String> webhook(
            @RequestBody String payload,
            @RequestHeader("Stripe-Signature") String sigHeader) {
        paiementService.traiterWebhook(payload, sigHeader);
        return ResponseEntity.ok("OK");
    }
}

// ==================== ADMIN ====================

@RestController
@RequestMapping("/api/admin")
@RequiredArgsConstructor
class AdminController {

    private final AdminService adminService;

    @PostMapping("/techniciens")
    public ResponseEntity<TechnicienResponse> ajouterTechnicien(
            @Valid @RequestBody TechnicienRequest req) {
        return ResponseEntity.ok(adminService.creerTechnicien(req));
    }

    @GetMapping("/techniciens")
    public ResponseEntity<List<TechnicienResponse>> listerTechniciens() {
        return ResponseEntity.ok(adminService.listerTechniciens());
    }

    @PutMapping("/techniciens/{id}")
    public ResponseEntity<TechnicienResponse> modifierTechnicien(
            @PathVariable UUID id, @Valid @RequestBody TechnicienRequest req) {
        return ResponseEntity.ok(adminService.modifierTechnicien(id, req));
    }

    @DeleteMapping("/techniciens/{id}")
    public ResponseEntity<Void> supprimerTechnicien(@PathVariable UUID id) {
        adminService.supprimerTechnicien(id);
        return ResponseEntity.noContent().build();
    }

    @GetMapping("/clients")
    public ResponseEntity<List<UserProfileResponse>> listerClients() {
        return ResponseEntity.ok(adminService.listerClients());
    }

    @GetMapping("/dashboard")
    public ResponseEntity<DashboardResponse> dashboard() {
        return ResponseEntity.ok(adminService.getDashboard());
    }
}
