package com.markup.dinerop.cooperative.domain.repository;

import com.markup.dinerop.cooperative.domain.entity.CooperativeBranch;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
import java.util.Optional;

public interface CooperativeBranchRepository extends JpaRepository<CooperativeBranch, Long> {
    List<CooperativeBranch> findByCooperativaIdOrderById(Long cooperativaId);
    List<CooperativeBranch> findByCiudadIgnoreCase(String ciudad);
    List<CooperativeBranch> findByProvinciaIgnoreCase(String provincia);
    List<CooperativeBranch> findByCiudadIgnoreCaseAndProvinciaIgnoreCase(String ciudad, String provincia);
    List<CooperativeBranch> findByCiudadIgnoreCaseAndProvinciaIgnoreCaseAndCooperativaIdIn(String ciudad, String provincia, List<Long> cooperativaIds);
}
