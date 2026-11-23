package com.markup.dinerop.admin.users.dto.response;

import com.markup.dinerop.auth.entity.Role;

import java.time.LocalDateTime;
import com.markup.dinerop.auth.entity.CooperativeAccessLevel;
import java.util.Set;

public record UserDetailResponse(

        Long id,

        String email,

        Role role,

        String status,

        Boolean active,

        Long cooperativaId,

        LocalDateTime createdAt,

        CooperativeAccessLevel cooperativeAccessLevel,

        Set<Long> branchIds

) {
}
