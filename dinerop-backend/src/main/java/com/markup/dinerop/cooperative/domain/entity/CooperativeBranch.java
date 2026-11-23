package com.markup.dinerop.cooperative.domain.entity;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Entity
@Table(name = "cooperative_branch")
@Getter
@Setter
@NoArgsConstructor
public class CooperativeBranch {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "cooperativa_id", nullable = false)
    private Long cooperativaId;

    @Column(nullable = false, length = 120)
    private String nombre;

    @Column(nullable = false, length = 120)
    private String ciudad;

    @Column(nullable = false, length = 120)
    private String provincia;

    @Column(length = 255)
    private String direccion;

    @Column(length = 30)
    private String telefono;
}
