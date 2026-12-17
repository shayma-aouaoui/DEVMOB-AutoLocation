package com.autolocation.user.security;

import com.autolocation.user.domain.model.Role;

import java.util.UUID;

/**
 * Lightweight authenticated principal stored in Spring's SecurityContext.
 */
public record AuthenticatedUser(UUID userId, String email, Role role) {
}
