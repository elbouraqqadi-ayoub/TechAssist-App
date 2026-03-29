package com.techassist.service;

import com.stripe.exception.StripeException;
import com.stripe.model.PaymentIntent;
import com.stripe.param.PaymentIntentCreateParams;
import com.techassist.dto.PaiementIntentRequest;
import com.techassist.dto.PaiementIntentResponse;
import com.techassist.model.Demande;
import com.techassist.model.Paiement;
import com.techassist.repository.DemandeRepository;
import com.techassist.repository.PaiementRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;

@Service
@RequiredArgsConstructor
@Slf4j
public class PaiementService {

    private final DemandeRepository demandeRepository;
    private final PaiementRepository paiementRepository;

    @Value("${stripe.webhook-secret}")
    private String webhookSecret;

    public PaiementIntentResponse creerIntent(PaiementIntentRequest req) {
        Demande demande = demandeRepository.findById(req.demandeId())
                .orElseThrow(() -> new RuntimeException("Demande non trouvée"));

        BigDecimal montant = demande.getMontant() != null ? demande.getMontant() : BigDecimal.valueOf(100);
        long montantCentimes = montant.multiply(BigDecimal.valueOf(100)).longValue();

        try {
            PaymentIntentCreateParams params = PaymentIntentCreateParams.builder()
                    .setAmount(montantCentimes)
                    .setCurrency("mad")
                    .putMetadata("demande_id", demande.getId().toString())
                    .setCaptureMethod(PaymentIntentCreateParams.CaptureMethod.MANUAL)
                    .build();

            PaymentIntent intent = PaymentIntent.create(params);

            // Enregistrer en base
            Paiement paiement = Paiement.builder()
                    .demande(demande)
                    .stripePaymentIntent(intent.getId())
                    .montant(montant)
                    .statut(Paiement.Statut.EN_ATTENTE)
                    .build();
            paiementRepository.save(paiement);

            return new PaiementIntentResponse(intent.getClientSecret(), intent.getId());
        } catch (StripeException e) {
            log.error("Erreur Stripe : {}", e.getMessage());
            throw new RuntimeException("Erreur lors de la création du paiement");
        }
    }

    public void traiterWebhook(String payload, String sigHeader) {
        // Vérification de la signature Stripe et traitement de l'événement
        log.info("Webhook Stripe reçu");
        // Implémentation du traitement des événements Stripe (payment_intent.succeeded, etc.)
    }
}
