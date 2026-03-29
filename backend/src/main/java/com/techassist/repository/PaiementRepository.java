package com.techassist.repository;

import com.techassist.model.Paiement;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import java.math.BigDecimal;
import java.util.Optional;
import java.util.UUID;

@Repository
public interface PaiementRepository extends JpaRepository<Paiement, UUID> {
    Optional<Paiement> findByDemandeId(UUID demandeId);
    Optional<Paiement> findByStripePaymentIntent(String paymentIntentId);

    @Query("SELECT COALESCE(SUM(p.montant), 0) FROM Paiement p WHERE p.statut = 'CAPTURE'")
    BigDecimal sumMontantCapture();
}
