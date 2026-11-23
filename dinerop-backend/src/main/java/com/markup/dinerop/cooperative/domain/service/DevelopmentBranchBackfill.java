package com.markup.dinerop.cooperative.domain.service;

import com.markup.dinerop.cooperative.domain.entity.CooperativeBranch;
import com.markup.dinerop.cooperative.domain.repository.CooperativeBranchRepository;
import com.markup.dinerop.cooperative.domain.repository.CooperativeRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.boot.ApplicationRunner;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.context.annotation.Profile;
import org.springframework.transaction.annotation.Transactional;

@Configuration
@Profile("dev")
@RequiredArgsConstructor
public class DevelopmentBranchBackfill {
    private final CooperativeRepository cooperatives;
    private final CooperativeBranchRepository branches;

    @Bean
    ApplicationRunner createLegacyBranchesForDevelopment() {
        return args -> backfill();
    }

    @Transactional
    public void backfill() {
        cooperatives.findAll().forEach(cooperative -> {
            if (!branches.findByCooperativaIdOrderById(cooperative.getId()).isEmpty()) return;
            var branch = new CooperativeBranch();
            branch.setCooperativaId(cooperative.getId());
            branch.setNombre(cooperative.getNombre() == null || cooperative.getNombre().isBlank() ? "Sede principal" : cooperative.getNombre());
            branch.setCiudad(cooperative.getCiudad() == null || cooperative.getCiudad().isBlank() ? "Sin ciudad" : cooperative.getCiudad());
            branch.setProvincia(cooperative.getProvincia() == null || cooperative.getProvincia().isBlank() ? "Sin provincia" : cooperative.getProvincia());
            branch.setDireccion(cooperative.getDireccion());
            branch.setTelefono(cooperative.getTelefono());
            branches.save(branch);
        });
    }
}
