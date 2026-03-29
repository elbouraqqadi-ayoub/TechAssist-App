package com.techassist.model;

import jakarta.persistence.*;
import lombok.*;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.UUID;

@Entity
@Table(name = "paiement")
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class Paiement {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @OneToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "demande_id", unique = true)
    private Demande demande;

    private String stripePaymentIntent;

    @Column(precision = 10, scale = 2)
    private BigDecimal montant;

    @Enumerated(EnumType.STRING)
    private Statut statut;

    @Builder.Default
    private LocalDateTime dateTransaction = LocalDateTime.now();

    public enum Statut {
        EN_ATTENTE, CAPTURE, REMBOURSE
    }
}
