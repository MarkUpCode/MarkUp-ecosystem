package com.markup.dinerop.auth.entity;

import jakarta.persistence.*;
import lombok.*;
import org.hibernate.annotations.CreationTimestamp;
import org.springframework.security.core.GrantedAuthority;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.userdetails.UserDetails;

import java.time.LocalDateTime;
import java.util.Collection;
import java.util.List;
import java.util.Set;
import java.util.HashSet;

@Entity
@Table(name = "users")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class User implements UserDetails {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id_user")
    private Long idUser;

    @Column(nullable = false, unique = true, length = 150)
    private String email;

    @Column
    private String password;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 20)
    private Role role;

    @Column(nullable = false, length = 30)
    private String status;
    // PENDING_ACTIVATION | ACTIVE | DISABLED

    @Column(nullable = false)
    private Boolean active;

    @CreationTimestamp
    @Column(name = "created_at", updatable = false)
    private LocalDateTime createdAt;

    @Column(name = "cooperativa_id")
    private Long cooperativaId;

    @Enumerated(EnumType.STRING)
    @Column(name = "cooperative_access_level", nullable = false, length = 30)
    @Builder.Default
    private CooperativeAccessLevel cooperativeAccessLevel = CooperativeAccessLevel.COOPERATIVE_ADMIN;

    @ElementCollection(fetch = FetchType.EAGER)
    @CollectionTable(name = "user_cooperative_branch_access", joinColumns = @JoinColumn(name = "user_id"))
    @Column(name = "branch_id")
    @Builder.Default
    private Set<Long> assignedBranchIds = new HashSet<>();

    @Column(name = "first_name", length = 100)
    private String firstName;

    @Column(name = "last_name", length = 100)
    private String lastName;

    @Column(length = 30)
    private String phone;

    // ===== Spring Security =====

    @Override
    public Collection<? extends GrantedAuthority> getAuthorities() {
        return List.of(new SimpleGrantedAuthority("ROLE_" + role.name()));
    }

    @Override
    public String getUsername() {
        return email;
    }

    @Override public boolean isAccountNonExpired() { return true; }
    @Override public boolean isAccountNonLocked() { return true; }
    @Override public boolean isCredentialsNonExpired() { return true; }

    @Override
    public boolean isEnabled() {
        return Boolean.TRUE.equals(active) && "ACTIVE".equals(status);
    }

    @PrePersist
    @PreUpdate
    private void applyCooperativeAccessDefaults() {
        if (cooperativeAccessLevel == null) cooperativeAccessLevel = CooperativeAccessLevel.COOPERATIVE_ADMIN;
        if (assignedBranchIds == null) assignedBranchIds = new HashSet<>();
    }
}

