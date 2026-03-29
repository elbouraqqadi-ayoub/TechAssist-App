package com.techassist.model;

import jakarta.persistence.*;
import lombok.*;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.UUID;

@Entity
@Table(name = "demande")
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class Demande {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "client_id", nullable = false)
    private Utilisateur client;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "technicien_id")
    private Technicien technicien;

    @Column(nullable = false)
    private String categorie;

    @Column(nullable = false, columnDefinition = "TEXT")
    private String description;

    @Enumerated(EnumType.STRING)
    @Builder.Default
    private Statut statut = Statut.CREEE;

    @Builder.Default
    private LocalDateTime dateCreation = LocalDateTime.now();

    private LocalDateTime dateAcceptation;
    private LocalDateTime dateFin;

    @Column(nullable = false)
    private String adresseIntervention;

    private Double latitude;
    private Double longitude;

    @Column(precision = 10, scale = 2)
    private BigDecimal montant;

    @Builder.Default
    private boolean urgence = false;

    public enum Statut {
        CREEE, NOTIFIEE, ACCEPTEE, EN_COURS,
        REALISEE, CONFIRMEE, EVALUEE, CLOTUREE
    }
}
