package com.markup.dinerop.auth.service;

import com.markup.dinerop.auth.entity.CooperativeAccessLevel;
import com.markup.dinerop.auth.entity.User;
import com.markup.dinerop.cooperative.domain.repository.CooperativeBranchRepository;
import com.markup.dinerop.credit.infrastructure.repository.SolicitudCooperativaRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
public class CooperativeAccessService {
    private final CooperativeBranchRepository branches;
    private final SolicitudCooperativaRepository requests;

    public boolean hasCooperativeWideAccess(User user) {
        return user != null && user.getRole() == com.markup.dinerop.auth.entity.Role.COOPERATIVE
                && (user.getCooperativeAccessLevel() == null || user.getCooperativeAccessLevel() == CooperativeAccessLevel.COOPERATIVE_ADMIN);
    }

    public void requireCooperativeWideAccess(User user) {
        if (!hasCooperativeWideAccess(user)) throw new AccessDeniedException("Se requiere acceso general de la cooperativa.");
    }

    public void requireRequestAccess(User user, Long solicitudId) {
        if (hasCooperativeWideAccess(user)) return;
        if (user == null || user.getCooperativaId() == null || user.getAssignedBranchIds() == null || user.getAssignedBranchIds().isEmpty())
            throw new AccessDeniedException("No hay sucursales asignadas a este usuario.");
        var application = requests.findBySolicitudIdAndCooperativaId(solicitudId, user.getCooperativaId())
                .orElseThrow(() -> new AccessDeniedException("Solicitud no pertenece a esta cooperativa"))
                .getCreditRequest();
        if (application == null) throw new AccessDeniedException("Solicitud no encontrada.");
        boolean allowed = branches.findAllById(user.getAssignedBranchIds()).stream().anyMatch(branch ->
                equalsIgnoreCase(branch.getCiudad(), application.getCity())
                        && (application.getProvince() == null || application.getProvince().isBlank()
                        || equalsIgnoreCase(branch.getProvincia(), application.getProvince())));
        if (!allowed) throw new AccessDeniedException("La solicitud no pertenece a una sucursal asignada.");
    }

    private boolean equalsIgnoreCase(String left, String right) {
        return left != null && right != null && left.trim().equalsIgnoreCase(right.trim());
    }
}
