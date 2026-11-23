package com.markup.dinerop.cooperative.infrastructure.web;

import com.markup.dinerop.auth.entity.User;
import com.markup.dinerop.auth.service.CooperativeAccessService;
import com.markup.dinerop.cooperative.domain.entity.CooperativeBranch;
import com.markup.dinerop.cooperative.domain.repository.CooperativeBranchRepository;
import com.markup.dinerop.cooperative.dto.CooperativeBranchDto;
import com.markup.dinerop.cooperative.dto.CooperativeBranchRequest;
import jakarta.persistence.EntityNotFoundException;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;
import java.util.List;

@RestController
@RequestMapping("/api/credits/cooperative/me/branches")
@RequiredArgsConstructor
@PreAuthorize("hasRole('COOPERATIVE') and @cooperativeAccessService.hasCooperativeWideAccess(principal)")
public class CooperativeBranchController {
    private final CooperativeBranchRepository branches;

    @GetMapping
    public List<CooperativeBranchDto> list(@AuthenticationPrincipal User user) {
        return branches.findByCooperativaIdOrderById(user.getCooperativaId()).stream().map(this::toDto).toList();
    }

    @PostMapping
    public CooperativeBranchDto create(@AuthenticationPrincipal User user, @Valid @RequestBody CooperativeBranchRequest request) {
        var branch = new CooperativeBranch();
        branch.setCooperativaId(user.getCooperativaId());
        apply(branch, request);
        return toDto(branches.save(branch));
    }

    @PutMapping("/{branchId}")
    public CooperativeBranchDto update(@AuthenticationPrincipal User user, @PathVariable Long branchId, @Valid @RequestBody CooperativeBranchRequest request) {
        var branch = owned(user.getCooperativaId(), branchId);
        apply(branch, request);
        return toDto(branches.save(branch));
    }

    @DeleteMapping("/{branchId}")
    public void delete(@AuthenticationPrincipal User user, @PathVariable Long branchId) {
        if (branches.findByCooperativaIdOrderById(user.getCooperativaId()).size() <= 1)
            throw new IllegalArgumentException("La cooperativa debe conservar al menos una sucursal.");
        branches.delete(owned(user.getCooperativaId(), branchId));
    }

    private CooperativeBranch owned(Long cooperativeId, Long branchId) {
        return branches.findById(branchId).filter(b -> b.getCooperativaId().equals(cooperativeId))
                .orElseThrow(() -> new EntityNotFoundException("Sucursal no encontrada."));
    }
    private void apply(CooperativeBranch branch, CooperativeBranchRequest request) {
        branch.setNombre(request.nombre().trim()); branch.setCiudad(request.ciudad().trim());
        branch.setProvincia(request.provincia().trim()); branch.setDireccion(request.direccion()); branch.setTelefono(request.telefono());
    }
    private CooperativeBranchDto toDto(CooperativeBranch branch) {
        return new CooperativeBranchDto(branch.getId(), branch.getNombre(), branch.getCiudad(), branch.getProvincia(), branch.getDireccion(), branch.getTelefono());
    }
}
