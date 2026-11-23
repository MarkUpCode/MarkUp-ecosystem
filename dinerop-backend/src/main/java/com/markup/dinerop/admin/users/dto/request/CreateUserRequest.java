package com.markup.dinerop.admin.users.dto.request;

import com.markup.dinerop.auth.entity.Role;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import java.util.Set;
import com.markup.dinerop.auth.entity.CooperativeAccessLevel;

public record CreateUserRequest(

        @Email
        @NotBlank
        String email,

        @NotBlank
        String firstName,

        @NotBlank
        String lastName,

        String phone,

        @NotNull
        Role role,

        Long cooperativaId,

        CooperativeAccessLevel cooperativeAccessLevel,

        Set<Long> branchIds

) {
    public CreateUserRequest(String email, String firstName, String lastName, String phone, Role role, Long cooperativaId) {
        this(email, firstName, lastName, phone, role, cooperativaId, null, null);
    }
}
