package com.autolocation.user.service;

import com.autolocation.user.domain.model.Role;
import com.autolocation.user.domain.model.User;
import com.autolocation.user.dto.AuthDtos.*;
import com.autolocation.user.exception.ApiException;
import com.autolocation.user.repository.UserRepository;
import com.autolocation.user.security.JwtService;
import io.jsonwebtoken.Claims;
import io.jsonwebtoken.JwtException;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.UUID;

@Service
public class AuthService {

    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;
    private final JwtService jwtService;
    private final UserService userService;

    public AuthService(
            UserRepository userRepository,
            PasswordEncoder passwordEncoder,
            JwtService jwtService,
            UserService userService
    ) {
        this.userRepository = userRepository;
        this.passwordEncoder = passwordEncoder;
        this.jwtService = jwtService;
        this.userService = userService;
    }

    @Transactional
    public AuthResponse register(RegisterRequest request) {
        String normalizedEmail = request.email().trim().toLowerCase();
        if (userRepository.existsByEmailIgnoreCase(normalizedEmail)) {
            throw new ApiException(HttpStatus.CONFLICT, "An account with this email already exists");
        }

        // Prevent self-registration as ADMIN or FLEET_MANAGER
        Role requestedRole = request.role() != null ? request.role() : Role.CLIENT;
        if (requestedRole == Role.ADMIN || requestedRole == Role.FLEET_MANAGER) {
            throw new ApiException(HttpStatus.FORBIDDEN, "Self-registration is only allowed for CLIENT or CHAUFFEUR roles");
        }

        User user = new User();
        user.setEmail(normalizedEmail);
        user.setPasswordHash(passwordEncoder.encode(request.password()));
        user.setFirstName(request.firstName().trim());
        user.setLastName(request.lastName().trim());
        user.setPhone(request.phone() != null ? request.phone().trim() : null);
        user.setRole(requestedRole);
        user.setActive(true);

        User saved = userRepository.save(user);
        return buildAuthResponse(saved);
    }

    @Transactional(readOnly = true)
    public AuthResponse login(LoginRequest request) {
        User user = userRepository.findByEmailIgnoreCase(request.email().trim())
                .orElseThrow(() -> new ApiException(HttpStatus.UNAUTHORIZED, "Invalid email or password"));

        if (!user.isActive() || user.getDeletedAt() != null) {
            throw new ApiException(HttpStatus.FORBIDDEN, "This account is deactivated");
        }

        if (!passwordEncoder.matches(request.password(), user.getPasswordHash())) {
            throw new ApiException(HttpStatus.UNAUTHORIZED, "Invalid email or password");
        }

        return buildAuthResponse(user);
    }

    @Transactional(readOnly = true)
    public AuthResponse refresh(RefreshRequest request) {
        try {
            Claims claims = jwtService.parseClaims(request.refreshToken());
            if (!jwtService.isTokenType(claims, "REFRESH")) {
                throw new ApiException(HttpStatus.UNAUTHORIZED, "Provided token is not a refresh token");
            }
            UUID userId = UUID.fromString(claims.getSubject());
            User user = userRepository.findById(userId)
                    .orElseThrow(() -> new ApiException(HttpStatus.UNAUTHORIZED, "User not found"));

            if (!user.isActive() || user.getDeletedAt() != null) {
                throw new ApiException(HttpStatus.FORBIDDEN, "This account is deactivated");
            }

            return buildAuthResponse(user);
        } catch (JwtException | IllegalArgumentException ex) {
            throw new ApiException(HttpStatus.UNAUTHORIZED, "Invalid or expired refresh token");
        }
    }

    private AuthResponse buildAuthResponse(User user) {
        String accessToken = jwtService.generateAccessToken(user);
        String refreshToken = jwtService.generateRefreshToken(user);
        return new AuthResponse(
                accessToken,
                refreshToken,
                "Bearer",
                jwtService.getAccessExpirationSeconds(),
                userService.toProfileResponse(user)
        );
    }
}
