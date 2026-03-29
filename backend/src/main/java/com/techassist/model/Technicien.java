package com.techassist.model;

import jakarta.persistence.*;
import lombok.*;
import java.math.BigDecimal;
import java.util.UUID;

@Entity
@Table(name = "technicien")
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class Technicien {

    @Id
    private UUID id;

    @OneToOne(fetch = FetchType.LAZY)
    @MapsId
    @JoinColumn(name = "id")
    private Utilisateur utilisateur;

    @Column(columnDefinition = "TEXT[]")
    private String[] specialites; // ex: {"reseau","logiciel"}

    @Builder.Default
    @Column(precision = 3, scale = 2)
    private BigDecimal noteMoyenne = BigDecimal.ZERO;

    @Builder.Default
    private Integer nombreAvis = 0;

    @Column(precision = 10, scale = 2)
    private BigDecimal tarifHoraire;

    private String stripeAccountId;

    @Builder.Default
    private Boolean disponible = true;

    private String fcmToken; // Token Firebase Cloud Messaging
}
