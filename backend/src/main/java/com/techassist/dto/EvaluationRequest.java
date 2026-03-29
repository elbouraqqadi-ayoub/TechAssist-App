package com.techassist.dto;

import jakarta.validation.constraints.*;

public record EvaluationRequest(
        @NotNull @Min(1) @Max(5) Integer note,
        String commentaire
) {}
