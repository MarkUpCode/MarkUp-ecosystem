package com.markup.dinerop.cooperative.domain.service;

import com.markup.dinerop.cooperative.domain.entity.Cooperative;
import com.markup.dinerop.cooperative.domain.entity.CooperativeBranch;
import com.markup.dinerop.cooperative.domain.entity.CooperativeRate;
import com.markup.dinerop.cooperative.domain.entity.CreditProductCategory;
import com.markup.dinerop.cooperative.domain.entity.enums.CreditType;
import com.markup.dinerop.cooperative.domain.repository.CooperativeRateRepository;
import com.markup.dinerop.cooperative.domain.repository.CooperativeBranchRepository;
import com.markup.dinerop.cooperative.domain.repository.CooperativeRepository;
import com.markup.dinerop.cooperative.dto.CooperativeDto;
import com.markup.dinerop.cooperative.dto.CooperativeRateDto;
import com.markup.dinerop.cooperative.dto.CreateCooperativeDto;
import com.markup.dinerop.cooperative.dto.InternalCooperativeDto;
import jakarta.persistence.EntityNotFoundException;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.util.List;
import java.util.Set;

@Service
@RequiredArgsConstructor
public class CooperativeService {

    private final CooperativeRepository cooperativeRepository;
    private final CooperativeRateRepository cooperativeRateRepository;
    private final CooperativeBranchRepository branchRepository;
    private final FinancialProductService financialProductService;

    public List<CooperativeDto> getAll() {
        return cooperativeRepository.findAll()
                .stream()
                .map(this::toDto)
                .toList();
    }

    public List<CooperativeDto> findByCity(String city) {
        return cooperativeRepository.findAllById(branchRepository.findByCiudadIgnoreCase(city).stream().map(b -> b.getCooperativaId()).distinct().toList())
                .stream()
                .map(this::toDto)
                .toList();
    }

    public List<CooperativeDto> findByProvince(String province) {
        return cooperativeRepository.findAllById(branchRepository.findByProvinciaIgnoreCase(province).stream().map(b -> b.getCooperativaId()).distinct().toList())
                .stream()
                .map(this::toDto)
                .toList();
    }

    public Cooperative getById(Long id) {
        return cooperativeRepository.findById(id)
                .orElseThrow(() -> new EntityNotFoundException("Cooperativa no encontrada con ID: " + id));
    }

    public CooperativeDto getCooperativeDtoById(Long id) {
        return toDto(getById(id));
    }

    @Transactional
    public CooperativeDto create(CreateCooperativeDto dto) {
        validateAnnualRate(dto.getTasaAnual());

        Cooperative cooperative = new Cooperative();
        cooperative.setNombre(dto.getNombre());
        cooperative.setCiudad(dto.getCiudad());
        cooperative.setProvincia(dto.getProvincia());
        cooperative.setDireccion(dto.getDireccion());
        cooperative.setTelefono(dto.getTelefono());
        cooperative.setPaginaWeb(dto.getPaginaWeb());
        cooperative.setLogoUrl(dto.getLogoUrl());
        cooperative.setCalificacion(dto.getCalificacion());
        cooperative.setMontoMaximoCredito(
                dto.getMontoMaximoCredito() != null ? dto.getMontoMaximoCredito() : BigDecimal.ZERO
        );

        cooperative = cooperativeRepository.save(cooperative);
        CooperativeBranch primaryBranch = new CooperativeBranch();
        primaryBranch.setCooperativaId(cooperative.getId());
        primaryBranch.setNombre("Sede principal");
        primaryBranch.setCiudad(cooperative.getCiudad());
        primaryBranch.setProvincia(cooperative.getProvincia());
        primaryBranch.setDireccion(cooperative.getDireccion());
        primaryBranch.setTelefono(cooperative.getTelefono());
        branchRepository.save(primaryBranch);
        createDefaultRates(cooperative.getId(), dto.getTasaAnual());

        return toDto(cooperative);
    }

    public List<InternalCooperativeDto> findInternalByCity(String city) {
        return cooperativeRepository.findAllById(branchRepository.findByCiudadIgnoreCase(city).stream().map(b -> b.getCooperativaId()).distinct().toList())
                .stream()
                .map(this::toInternalDto)
                .toList();
    }

    public InternalCooperativeDto getInternalById(Long id) {
        return toInternalDto(getById(id));
    }

    public List<InternalCooperativeDto> findInternalEligible(String city, BigDecimal minAmount) {
        String safeCity = city == null ? "" : city.trim();
        BigDecimal safeAmount = minAmount == null ? BigDecimal.ZERO : minAmount;

        return cooperativeRepository
                .findByCiudadIgnoreCaseAndMontoMaximoCreditoGreaterThanEqual(safeCity, safeAmount)
                .stream()
                .map(this::toInternalDto)
                .toList();
    }

    public List<Cooperative> getEligibleCooperatives(
            String ciudad,
            String provincia,
            BigDecimal amount,
            com.markup.dinerop.credit.domain.model.enums.CreditType creditType
    ) {
        if (amount == null || creditType == null) return List.of();
        BigDecimal safeAmount = amount;
        String safeCity = ciudad == null ? "" : ciudad.trim();
        String safeProvince = provincia == null ? "" : provincia.trim();
        CreditProductCategory category = CreditProductCategory.valueOf(creditType.name());
        Set<Long> eligibleProductCooperativeIds = financialProductService
                .getCooperativeIdsWithEligibleCreditProduct(category, safeAmount);
        if (eligibleProductCooperativeIds.isEmpty()) return List.of();

        List<Cooperative> candidates;
        List<Long> eligibleIds = eligibleProductCooperativeIds.stream().toList();
        if (!safeCity.isBlank() && !safeProvince.isBlank()) {
            candidates = cooperativeRepository.findAllById(branchRepository.findByCiudadIgnoreCaseAndProvinciaIgnoreCaseAndCooperativaIdIn(safeCity, safeProvince, eligibleIds).stream().map(b -> b.getCooperativaId()).distinct().toList());
        } else if (!safeCity.isBlank()) {
            candidates = cooperativeRepository.findAllById(branchRepository.findByCiudadIgnoreCase(safeCity).stream().map(b -> b.getCooperativaId()).filter(eligibleProductCooperativeIds::contains).distinct().toList());
        } else if (!safeProvince.isBlank()) {
            candidates = cooperativeRepository.findAllById(branchRepository.findByProvinciaIgnoreCase(safeProvince).stream().map(b -> b.getCooperativaId()).filter(eligibleProductCooperativeIds::contains).distinct().toList());
        } else {
            candidates = cooperativeRepository.findAllById(eligibleIds);
        }

        return candidates.stream()
                .filter(cooperative -> eligibleProductCooperativeIds.contains(cooperative.getId()))
                .toList();
    }

    public Double getActiveRate(Long cooperativeId, CreditType creditType) {
        return getActiveRateEntity(cooperativeId, creditType).getTasaAnual().doubleValue();
    }

    public Double getActiveRate(
            Long cooperativeId,
            com.markup.dinerop.credit.domain.model.enums.CreditType creditType
    ) {
        return getActiveRate(cooperativeId, CreditType.valueOf(creditType.name()));
    }

    public Double getOfferRate(Long cooperativeId, BigDecimal amount, Integer months,
                               com.markup.dinerop.credit.domain.model.enums.CreditType creditType) {
        CreditProductCategory category = CreditProductCategory.valueOf(creditType.name());
        return financialProductService.applicableCreditRate(cooperativeId, category, amount, months)
                .orElseGet(() -> BigDecimal.valueOf(getActiveRate(cooperativeId, creditType))).doubleValue();
    }

    public CooperativeRateDto getActiveRateDto(Long cooperativeId, CreditType creditType) {
        CooperativeRate rate = getActiveRateEntity(cooperativeId, creditType);
        return new CooperativeRateDto(cooperativeId, creditType, rate.getTasaAnual());
    }

    private CooperativeRate getActiveRateEntity(Long cooperativeId, CreditType creditType) {
        return cooperativeRateRepository
                .findByCooperativaIdAndTipoCreditoAndActivaTrue(cooperativeId, creditType)
                .orElseThrow(() -> new IllegalArgumentException(
                        "No existe tasa activa para cooperativaId=" + cooperativeId +
                                " y tipoCredito=" + creditType
                ));
    }

    private void createDefaultRates(Long cooperativeId, BigDecimal tasaAnual) {
        for (CreditType creditType : CreditType.values()) {
            cooperativeRateRepository.save(
                    CooperativeRate.builder()
                            .cooperativaId(cooperativeId)
                            .tipoCredito(creditType)
                            .tasaAnual(tasaAnual)
                            .activa(true)
                            .build()
            );
        }
    }

    private void validateAnnualRate(BigDecimal tasaAnual) {
        if (tasaAnual == null || tasaAnual.compareTo(BigDecimal.ZERO) <= 0
                || tasaAnual.compareTo(BigDecimal.valueOf(100)) > 0) {
            throw new IllegalArgumentException("La tasa anual debe estar entre 0 y 100");
        }
    }

    private CooperativeDto toDto(Cooperative cooperative) {
        CooperativeDto dto = new CooperativeDto();
        dto.setId(cooperative.getId());
        dto.setNombre(cooperative.getNombre());
        dto.setCiudad(cooperative.getCiudad());
        dto.setProvincia(cooperative.getProvincia());
        dto.setDireccion(cooperative.getDireccion());
        dto.setTelefono(cooperative.getTelefono());
        dto.setPaginaWeb(cooperative.getPaginaWeb());
        dto.setLogoUrl(cooperative.getLogoUrl());
        dto.setCalificacion(cooperative.getCalificacion());
        dto.setMontoMaximoCredito(cooperative.getMontoMaximoCredito());
        dto.setSucursales(branchRepository.findByCooperativaIdOrderById(cooperative.getId()).stream()
                .map(b -> new com.markup.dinerop.cooperative.dto.CooperativeBranchDto(b.getId(), b.getNombre(), b.getCiudad(), b.getProvincia(), b.getDireccion(), b.getTelefono())).toList());
        return dto;
    }

    private InternalCooperativeDto toInternalDto(Cooperative cooperative) {
        InternalCooperativeDto dto = new InternalCooperativeDto();
        dto.setId(cooperative.getId());
        dto.setNombre(cooperative.getNombre());
        dto.setCiudad(cooperative.getCiudad());
        dto.setMontoMaximoCredito(cooperative.getMontoMaximoCredito());
        return dto;
    }
}
