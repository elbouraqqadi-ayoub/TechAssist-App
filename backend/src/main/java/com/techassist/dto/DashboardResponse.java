package com.techassist.dto;

import java.math.BigDecimal;

public record DashboardResponse(
        long totalDemandes,
        long demandesEnCours,
        long demandesCloses,
        long totalClients,
        long totalTechniciens,
        BigDecimal chiffreAffaires,
        double tauxSatisfaction
) {}
