package hospital_management;

import java.util.List;
import java.util.Set;

import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

@RestController
@RequestMapping("/api/users")
@CrossOrigin
public class UserController {

    private final JdbcTemplate jdbc;
    private final BCryptPasswordEncoder passwordEncoder =
            new BCryptPasswordEncoder();

    public UserController(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @GetMapping
    public List<User> getAllUsers() {
        return jdbc.query(
            "SELECT User_ID, Username, Role, Doctor_ID FROM Users ORDER BY User_ID",
            (rs, rowNum) -> mapUser(rs)
        );
    }

    @GetMapping("/{id}")
    public User getUserById(@PathVariable int id) {
        List<User> users = jdbc.query(
            "SELECT User_ID, Username, Role, Doctor_ID FROM Users WHERE User_ID = ?",
            (rs, rowNum) -> mapUser(rs),
            id
        );

        if (users.isEmpty()) {
            throw new ResponseStatusException(
                HttpStatus.NOT_FOUND, "User not found"
            );
        }

        return users.get(0);
    }

    @PostMapping
    public String addUser(@RequestBody UserRequest user) {
        validateUser(user);

        String encryptedPassword =
                passwordEncoder.encode(user.password());

        jdbc.update(
            "INSERT INTO Users (User_ID, Username, Password, Role, Doctor_ID) VALUES (?, ?, ?, ?, ?)",
            user.userId(),
            user.username(),
            encryptedPassword,
            user.role(),
            user.doctorId()
        );

        return "User added successfully";
    }

    @PutMapping("/{id}")
    public String updateUser(
        @PathVariable int id,
        @RequestBody UserRequest user
    ) {
        if (user.username() == null || user.username().isBlank()
                || user.role() == null || user.role().isBlank()) {
            throw new ResponseStatusException(
                HttpStatus.BAD_REQUEST,
                "Username and role are required"
            );
        }
        if (user.password() != null && !user.password().isBlank()
                && user.password().length() < 8) {
            throw new ResponseStatusException(
                HttpStatus.BAD_REQUEST,
                "Password must contain at least 8 characters."
            );
        }
        validateDoctorAssignment(user);

        int rows;

        if (user.password() != null && !user.password().isBlank()) {
            String encryptedPassword =
                    passwordEncoder.encode(user.password());

            rows = jdbc.update(
                "UPDATE Users SET Username = ?, Password = ?, Role = ?, Doctor_ID = ? WHERE User_ID = ?",
                user.username(),
                encryptedPassword,
                user.role(),
                user.doctorId(),
                id
            );
        } else {
            rows = jdbc.update(
                "UPDATE Users SET Username = ?, Role = ?, Doctor_ID = ? WHERE User_ID = ?",
                user.username(),
                user.role(),
                user.doctorId(),
                id
            );
        }

        if (rows == 0) {
            throw new ResponseStatusException(
                HttpStatus.NOT_FOUND, "User not found"
            );
        }

        return "User updated successfully";
    }

    @DeleteMapping("/{id}")
    public String deleteUser(@PathVariable int id) {
        int rows = jdbc.update(
            "DELETE FROM Users WHERE User_ID = ?",
            id
        );

        if (rows == 0) {
            throw new ResponseStatusException(
                HttpStatus.NOT_FOUND, "User not found"
            );
        }

        return "User deleted successfully";
    }

    private void validateUser(UserRequest user) {
        if (user.userId() == null
                || user.username() == null
                || user.username().isBlank()
                || user.password() == null
                || user.password().isBlank()
                || user.role() == null
                || user.role().isBlank()) {

            throw new ResponseStatusException(
                HttpStatus.BAD_REQUEST,
                "User ID, username, password and role are required"
            );
        }
        if (user.password().length() < 8) {
            throw new ResponseStatusException(
                HttpStatus.BAD_REQUEST,
                "Password must contain at least 8 characters."
            );
        }
        validateDoctorAssignment(user);
    }

    private void validateDoctorAssignment(UserRequest user) {
        if (!Set.of("Admin", "Receptionist", "Doctor").contains(user.role())) {
            throw new ResponseStatusException(
                HttpStatus.BAD_REQUEST,
                "Role must be Admin, Receptionist or Doctor."
            );
        }
        if ("Doctor".equals(user.role()) && user.doctorId() == null) {
            throw new ResponseStatusException(
                HttpStatus.BAD_REQUEST,
                "Select the doctor record linked to this account."
            );
        }
        if (!"Doctor".equals(user.role()) && user.doctorId() != null) {
            throw new ResponseStatusException(
                HttpStatus.BAD_REQUEST,
                "Only Doctor accounts can be linked to a doctor record."
            );
        }
    }

    private User mapUser(java.sql.ResultSet rs) throws java.sql.SQLException {
        int doctorId = rs.getInt("DOCTOR_ID");
        boolean doctorIdIsNull = rs.wasNull();
        return new User(
            rs.getInt("USER_ID"),
            rs.getString("USERNAME"),
            rs.getString("ROLE"),
            doctorIdIsNull ? null : doctorId
        );
    }

    public record User(
        int userId,
        String username,
        String role,
        Integer doctorId
    ) {}

    public record UserRequest(
        Integer userId,
        String username,
        String password,
        String role,
        Integer doctorId
    ) {}
}