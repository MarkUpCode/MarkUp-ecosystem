package com.markup.dinerop.admin.cooperative.dto.request;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;

import java.math.BigDecimal;
import java.util.List;
import com.markup.dinerop.cooperative.dto.CooperativeBranchDto;

public record UpdateCooperativeRequest(

        @NotBlank
        String nombre,

        @NotBlank
        String ciudad,

        @NotBlank
        String provincia,

        String direccion,

        String telefono,

        String paginaWeb,

        String logoUrl,

        Double calificacion,

        @NotNull
        BigDecimal montoMaximoCredito,

        List<CooperativeBranchDto> sucursales

) {
}
