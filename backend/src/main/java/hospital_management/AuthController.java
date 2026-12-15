
package hospital_management;

import java.util.List;
import java.util.Set;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpSession;

import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

@RestController
@RequestMapping("/api/auth")
@CrossOrigin
public class AuthController {

    private final JdbcTemplate jdbc;

    private final BCryptPasswordEncoder passwordEncoder =
            new BCryptPasswordEncoder();

    public AuthController(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    // STAFF REGISTRATION
    @PostMapping("/register")
    public RegisterResponse register(
            @RequestBody RegisterRequest request,
            HttpSession currentSession) {
        if (!"Admin".equals(currentSession.getAttribute("role"))) {
            throw new ResponseStatusException(
                    HttpStatus.FORBIDDEN,
                    "Only an administrator can create staff accounts."
            );
        }

        if (request.username() == null || request.username().isBlank()
                || request.password() == null || request.password().isBlank()
                || request.confirmPassword() == null
                || request.confirmPassword().isBlank()) {

            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST,
                    "Username and password fields are required"
            );
        }

        String username = request.username().trim();

        if (request.password().length() < 8) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST,
                    "Password must contain at least 8 characters"
            );
        }

        if (!request.password().equals(request.confirmPassword())) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST,
                    "Passwords do not match"
            );
        }

        Integer usernameCount = jdbc.queryForObject(
                "SELECT COUNT(*) FROM USERS WHERE LOWER(USERNAME) = LOWER(?)",
                Integer.class,
                username
        );

        if (usernameCount != null && usernameCount > 0) {
            throw new ResponseStatusException(
                    HttpStatus.CONFLICT,
                    "Username is already registered"
            );
        }

        Integer nextUserId = jdbc.queryForObject(
                "SELECT NVL(MAX(USER_ID), 0) + 1 FROM USERS",
                Integer.class
        );

        String encryptedPassword =
                passwordEncoder.encode(request.password());

        // Public registrations receive Receptionist role.
        String role = "Receptionist";

        jdbc.update(
                "INSERT INTO USERS (USER_ID, USERNAME, PASSWORD, ROLE) " +
                "VALUES (?, ?, ?, ?)",
                nextUserId,
                username,
                encryptedPassword,
                role
        );

        return new RegisterResponse(
                "Registration successful",
                nextUserId,
                username,
                role,
                null
        );
    }

    // STAFF LOGIN
    @PostMapping("/login")
    public LoginResponse login(
            @RequestBody LoginRequest request,
            HttpServletRequest servletRequest) {

        if (request.role() == null || request.role().isBlank()
                || request.username() == null || request.username().isBlank()
                || request.password() == null || request.password().isBlank()) {

            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST,
                    "Role, username and password are required"
            );
        }
        if (!Set.of("Admin", "Doctor", "Receptionist").contains(request.role())) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST,
                    "Select Admin, Doctor or Receptionist."
            );
        }

        List<LoginUser> users = jdbc.query(
                "SELECT USER_ID, USERNAME, PASSWORD, ROLE, DOCTOR_ID " +
                "FROM USERS WHERE USERNAME = ?",
                (rs, rowNum) -> {
                    int doctorId = rs.getInt("DOCTOR_ID");
                    Integer linkedDoctorId = rs.wasNull() ? null : doctorId;
                    return new LoginUser(
                            rs.getInt("USER_ID"),
                            rs.getString("USERNAME"),
                            rs.getString("PASSWORD"),
                            rs.getString("ROLE"),
                            linkedDoctorId
                    );
                },
                request.username().trim()
        );

        if (users.isEmpty()) {
            throw new ResponseStatusException(
                    HttpStatus.UNAUTHORIZED,
                    "Invalid username, password, or selected role"
            );
        }

        LoginUser user = users.get(0);
        String storedPassword = user.password();

        boolean passwordMatches;

        // Check whether password is BCrypt encrypted.
        if (storedPassword.startsWith("$2a$")
                || storedPassword.startsWith("$2b$")
                || storedPassword.startsWith("$2y$")) {

            passwordMatches = passwordEncoder.matches(
                    request.password(),
                    storedPassword
            );

        } else {
            // Support existing plain-text passwords temporarily.
            passwordMatches = request.password().equals(storedPassword);

            // Encrypt old password after successful login.
            if (passwordMatches) {
                String encryptedPassword =
                        passwordEncoder.encode(request.password());

                jdbc.update(
                        "UPDATE USERS SET PASSWORD = ? WHERE USER_ID = ?",
                        encryptedPassword,
                        user.userId()
                );
            }
        }

        if (!passwordMatches) {
            throw new ResponseStatusException(
                    HttpStatus.UNAUTHORIZED,
                    "Invalid username, password, or selected role"
            );
        }

        if (!user.role().equals(request.role())) {
            throw new ResponseStatusException(
                    HttpStatus.UNAUTHORIZED,
                    "Invalid username, password, or selected role"
            );
        }

        if ("Doctor".equals(user.role()) && user.doctorId() == null) {
            throw new ResponseStatusException(
                    HttpStatus.FORBIDDEN,
                    "This Doctor account is not linked to a doctor record. Ask an administrator to link it in Staff & Users."
            );
        }

        beginSession(
                servletRequest,
                user.userId(),
                user.username(),
                user.role(),
                user.doctorId()
        );

        return new LoginResponse(
                "Login successful",
                user.userId(),
                user.username(),
                user.role(),
                user.doctorId()
        );
    }

    @PostMapping("/logout")
    public String logout(HttpServletRequest request) {
        HttpSession session = request.getSession(false);
        if (session != null) {
            session.invalidate();
        }
        return "Logout successful";
    }

    @GetMapping("/session")
    public LoginResponse currentSession(HttpSession session) {
        Object userId = session.getAttribute("userId");
        Object username = session.getAttribute("username");
        Object role = session.getAttribute("role");
        if (!(userId instanceof Number id)
                || !(username instanceof String name)
                || !(role instanceof String userRole)) {
            throw new ResponseStatusException(
                    HttpStatus.UNAUTHORIZED, "Sign in is required.");
        }

        Object doctorId = session.getAttribute("doctorId");
        return new LoginResponse(
                "Session active",
                id.intValue(),
                name,
                userRole,
                doctorId instanceof Number number ? number.intValue() : null
        );
    }

    private void beginSession(
            HttpServletRequest request,
            int userId,
            String username,
            String role,
            Integer doctorId) {
        HttpSession existingSession = request.getSession(false);
        if (existingSession != null) {
            existingSession.invalidate();
        }

        HttpSession session = request.getSession(true);
        session.setAttribute("userId", userId);
        session.setAttribute("username", username);
        session.setAttribute("role", role);
        session.setAttribute("doctorId", doctorId);
    }

    // REQUEST AND RESPONSE MODELS
    public record RegisterRequest(
            String username,
            String password,
            String confirmPassword
    ) {}

    public record RegisterResponse(
            String message,
            int userId,
            String username,
            String role,
            Integer doctorId
    ) {}

    public record LoginRequest(
            String role,
            String username,
            String password
    ) {}

    public record LoginResponse(
            String message,
            int userId,
            String username,
            String role,
            Integer doctorId
    ) {}

    private record LoginUser(
            int userId,
            String username,
            String password,
            String role,
            Integer doctorId
    ) {}
}
