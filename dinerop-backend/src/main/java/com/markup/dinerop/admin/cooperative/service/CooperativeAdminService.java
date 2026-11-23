package com.markup.dinerop.admin.cooperative.service;

import com.markup.dinerop.admin.cooperative.dto.response.CooperativeDetailResponse;
import com.markup.dinerop.admin.cooperative.dto.response.CooperativeListItemResponse;
import com.markup.dinerop.admin.cooperative.dto.response.PagedCooperativesResponse;
import com.markup.dinerop.admin.cooperative.mapper.CooperativeAdminMapper;
import com.markup.dinerop.cooperative.domain.entity.Cooperative;
import com.markup.dinerop.cooperative.domain.entity.CooperativeRate;
import com.markup.dinerop.cooperative.domain.entity.enums.CreditType;
import com.markup.dinerop.cooperative.domain.repository.CooperativeRateRepository;
import com.markup.dinerop.cooperative.domain.repository.CooperativeRepository;
import com.markup.dinerop.cooperative.domain.entity.CooperativeBranch;
import com.markup.dinerop.cooperative.domain.repository.CooperativeBranchRepository;
import com.markup.dinerop.cooperative.dto.CooperativeBranchDto;
import jakarta.persistence.EntityNotFoundException;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import com.markup.dinerop.admin.cooperative.dto.request.CreateCooperativeRequest;
import com.markup.dinerop.admin.cooperative.exception.CooperativeNotFoundException;
import com.markup.dinerop.admin.cooperative.dto.request.UpdateCooperativeRequest;
import com.markup.dinerop.admin.cooperative.specification.CooperativeSpecification;
import org.springframework.data.jpa.domain.Specification;

import java.math.BigDecimal;

@Service
@RequiredArgsConstructor
public class CooperativeAdminService {

    private final CooperativeRepository cooperativeRepository;

    private final CooperativeRateRepository cooperativeRateRepository;
    private final CooperativeBranchRepository branchRepository;

    private final CooperativeAdminMapper mapper;

    public PagedCooperativesResponse getCooperatives(

            int page,

            int size,

            String search,

            String city,

            String province

    ) {

        Specification<Cooperative> specification =

                Specification
                        .where(CooperativeSpecification.hasSearch(search))
                        .and(CooperativeSpecification.hasCity(city))
                        .and(CooperativeSpecification.hasProvince(province));

        Page<Cooperative> cooperatives =

                cooperativeRepository.findAll(

                        specification,

                        PageRequest.of(page, size)
                );

        Page<CooperativeListItemResponse> mapped =
                mapper.toPage(cooperatives);

        return new PagedCooperativesResponse(

                mapped.getContent(),

                mapped.getNumber(),

                mapped.getSize(),

                mapped.getTotalElements(),

                mapped.getTotalPages(),

                mapped.isFirst(),

                mapped.isLast()

        );

    }

    public CooperativeDetailResponse getCooperative(
            Long id
    ) {

        Cooperative cooperative =
            cooperativeRepository.findById(id)
                    .orElseThrow(() ->
                            new CooperativeNotFoundException(id)
                    );

        return mapper.toDetail(cooperative, getStandardRate(cooperative.getId()), branchDtos(cooperative.getId()));

    }

    @Transactional
    public CooperativeDetailResponse createCooperative(
        CreateCooperativeRequest request
    ) {

        Cooperative cooperative = mapper.toEntity(request);

        cooperative = cooperativeRepository.save(cooperative);
        saveBranches(cooperative.getId(), request.sucursales(), cooperative);

        if (request.tasaAnual() != null) {
            createDefaultRates(cooperative.getId(), request.tasaAnual());
        }

        return mapper.toDetail(cooperative, request.tasaAnual(), branchDtos(cooperative.getId()));

    }

    @Transactional
    public CooperativeDetailResponse updateCooperative(

            Long id,

            UpdateCooperativeRequest request

    ) {

        Cooperative cooperative = cooperativeRepository
                .findById(id)
                .orElseThrow(() -> new CooperativeNotFoundException(id));

        mapper.updateEntity(cooperative, request);

        cooperative = cooperativeRepository.save(cooperative);

        if (request.sucursales() != null) {
            if (request.sucursales().isEmpty()) throw new IllegalArgumentException("La cooperativa debe conservar al menos una sucursal.");
            branchRepository.deleteAll(branchRepository.findByCooperativaIdOrderById(id));
            saveBranches(id, request.sucursales(), cooperative);
        }

        return mapper.toDetail(cooperative, getStandardRate(cooperative.getId()), branchDtos(cooperative.getId()));

    }

    public void deleteCooperative(Long id) {

        Cooperative cooperative = cooperativeRepository
                .findById(id)
                .orElseThrow(() -> new CooperativeNotFoundException(id));

        cooperativeRepository.delete(cooperative);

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

    private BigDecimal getStandardRate(Long cooperativeId) {
        return cooperativeRateRepository
                .findByCooperativaIdAndTipoCreditoAndActivaTrue(
                        cooperativeId,
                        CreditType.MICROCREDITO
                )
                .map(CooperativeRate::getTasaAnual)
                .orElse(null);
    }

    private void saveBranches(Long cooperativeId, java.util.List<CooperativeBranchDto> branches, Cooperative cooperative) {
        var values = branches == null || branches.isEmpty()
                ? java.util.List.of(new CooperativeBranchDto(null, "Sede principal", cooperative.getCiudad(), cooperative.getProvincia(), cooperative.getDireccion(), cooperative.getTelefono()))
                : branches;
        for (var dto : values) {
            if (dto.nombre() == null || dto.nombre().isBlank() || dto.ciudad() == null || dto.ciudad().isBlank() || dto.provincia() == null || dto.provincia().isBlank())
                throw new IllegalArgumentException("Cada sucursal debe tener nombre, ciudad y provincia.");
            var branch = new CooperativeBranch();
            branch.setCooperativaId(cooperativeId);
            branch.setNombre(dto.nombre().trim());
            branch.setCiudad(dto.ciudad().trim());
            branch.setProvincia(dto.provincia().trim());
            branch.setDireccion(dto.direccion());
            branch.setTelefono(dto.telefono());
            branchRepository.save(branch);
        }
    }

    private java.util.List<CooperativeBranchDto> branchDtos(Long cooperativeId) {
        return branchRepository.findByCooperativaIdOrderById(cooperativeId).stream()
                .map(b -> new CooperativeBranchDto(b.getId(), b.getNombre(), b.getCiudad(), b.getProvincia(), b.getDireccion(), b.getTelefono())).toList();
    }

}
