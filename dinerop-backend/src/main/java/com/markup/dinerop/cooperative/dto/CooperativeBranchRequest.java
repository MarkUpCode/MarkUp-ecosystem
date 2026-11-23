package com.markup.dinerop.cooperative.dto;

import jakarta.validation.constraints.NotBlank;

public record CooperativeBranchRequest(
        @NotBlank String nombre,
        @NotBlank String ciudad,
        @NotBlank String provincia,
        String direccion,
        String telefono
) {}
