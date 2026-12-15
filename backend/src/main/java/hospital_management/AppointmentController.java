
package hospital_management;

import java.sql.Date;
import java.util.List;

import jakarta.servlet.http.HttpSession;

import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

@RestController
@RequestMapping("/api/appointments")
@CrossOrigin
public class AppointmentController {

    private final JdbcTemplate jdbc;

    public AppointmentController(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    // GET all appointments
    @GetMapping
    public List<Appointment> getAllAppointments(HttpSession session) {
        if (isDoctor(session)) {
            return jdbc.query(
                "SELECT * FROM Appointment WHERE Doctor_ID = ? ORDER BY Appointment_ID",
                this::mapAppointment,
                doctorId(session)
            );
        }
        return jdbc.query(
            "SELECT * FROM Appointment ORDER BY Appointment_ID",
            this::mapAppointment
        );
    }

    // GET appointment by ID
    @GetMapping("/{id}")
    public Appointment getAppointmentById(
            @PathVariable int id, HttpSession session) {
        List<Appointment> appointments = isDoctor(session)
            ? jdbc.query(
                "SELECT * FROM Appointment WHERE Appointment_ID = ? AND Doctor_ID = ?",
                this::mapAppointment,
                id,
                doctorId(session)
            )
            : jdbc.query(
                "SELECT * FROM Appointment WHERE Appointment_ID = ?",
                this::mapAppointment,
                id
            );

        if (appointments.isEmpty()) {
            throw new ResponseStatusException(
                HttpStatus.NOT_FOUND, "Appointment not found"
            );
        }

        return appointments.get(0);
    }

    // POST new appointment
    @PostMapping
    public String addAppointment(
        @RequestBody AppointmentRequest appointment
    ) {
        jdbc.update(
            "INSERT INTO Appointment (Appointment_ID, Patient_ID, Doctor_ID, Appointment_Date, Appointment_Time, Status) VALUES (?, ?, ?, ?, ?, ?)",
            appointment.appointmentId(),
            appointment.patientId(),
            appointment.doctorId(),
            Date.valueOf(appointment.appointmentDate()),
            appointment.appointmentTime(),
            appointment.status()
        );

        return "Appointment added successfully";
    }

    // PUT update appointment
    @PutMapping("/{id}")
    public String updateAppointment(
        @PathVariable int id,
        @RequestBody AppointmentRequest appointment,
        HttpSession session
    ) {
        if (isDoctor(session)) {
            if (appointment.status() == null) {
                throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST, "Appointment status is required."
                );
            }
            int rows = jdbc.update(
                "UPDATE Appointment SET Status = ? WHERE Appointment_ID = ? AND Doctor_ID = ?",
                appointment.status(),
                id,
                doctorId(session)
            );
            if (rows == 0) {
                throw new ResponseStatusException(
                    HttpStatus.NOT_FOUND, "Appointment not found"
                );
            }
            return "Appointment status updated successfully";
        }

        int rows = jdbc.update(
            "UPDATE Appointment SET Patient_ID = ?, Doctor_ID = ?, Appointment_Date = ?, Appointment_Time = ?, Status = ? WHERE Appointment_ID = ?",
            appointment.patientId(),
            appointment.doctorId(),
            Date.valueOf(appointment.appointmentDate()),
            appointment.appointmentTime(),
            appointment.status(),
            id
        );

        if (rows == 0) {
            throw new ResponseStatusException(
                HttpStatus.NOT_FOUND, "Appointment not found"
            );
        }

        return "Appointment updated successfully";
    }

    // DELETE appointment
    @DeleteMapping("/{id}")
    public String deleteAppointment(@PathVariable int id) {
        int rows = jdbc.update(
            "DELETE FROM Appointment WHERE Appointment_ID = ?",
            id
        );

        if (rows == 0) {
            throw new ResponseStatusException(
                HttpStatus.NOT_FOUND, "Appointment not found"
            );
        }
        return "Appointment deleted successfully";
    }

    private Appointment mapAppointment(
            java.sql.ResultSet rs, int rowNum) throws java.sql.SQLException {
        return new Appointment(
            rs.getInt("APPOINTMENT_ID"),
            rs.getInt("PATIENT_ID"),
            rs.getInt("DOCTOR_ID"),
            rs.getDate("APPOINTMENT_DATE").toLocalDate(),
            rs.getString("APPOINTMENT_TIME"),
            rs.getString("STATUS")
        );
    }

    private boolean isDoctor(HttpSession session) {
        return "Doctor".equals(session.getAttribute("role"));
    }

    private int doctorId(HttpSession session) {
        Object value = session.getAttribute("doctorId");
        if (value instanceof Number number) {
            return number.intValue();
        }
        throw new ResponseStatusException(
            HttpStatus.FORBIDDEN, "Doctor account has no linked doctor record."
        );
    }

    // Appointment response
    public record Appointment(
        int appointmentId,
        int patientId,
        int doctorId,
        java.time.LocalDate appointmentDate,
        String appointmentTime,
        String status
    ) {}

    // Appointment request
    public record AppointmentRequest(
        Integer appointmentId,
        Integer patientId,
        Integer doctorId,
        java.time.LocalDate appointmentDate,
        String appointmentTime,
        String status
    ) {}
}
