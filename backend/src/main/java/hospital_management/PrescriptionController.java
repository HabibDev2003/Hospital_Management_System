
package hospital_management;

import java.sql.Date;
import java.util.List;

import jakarta.servlet.http.HttpSession;

import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

@RestController
@RequestMapping("/api/prescriptions")
@CrossOrigin
public class PrescriptionController {

    private final JdbcTemplate jdbc;

    public PrescriptionController(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    // GET all prescriptions
    @GetMapping
    public List<Prescription> getAllPrescriptions(HttpSession session) {
        if (isDoctor(session)) {
            return jdbc.query(
                "SELECT * FROM Prescription WHERE Doctor_ID = ? ORDER BY Prescription_ID",
                this::mapPrescription,
                doctorId(session)
            );
        }
        return jdbc.query(
            "SELECT * FROM Prescription ORDER BY Prescription_ID",
            this::mapPrescription
        );
    }

    // GET prescription by ID
    @GetMapping("/{id}")
    public Prescription getPrescriptionById(
            @PathVariable int id, HttpSession session) {
        List<Prescription> prescriptions = isDoctor(session)
            ? jdbc.query(
                "SELECT * FROM Prescription WHERE Prescription_ID = ? AND Doctor_ID = ?",
                this::mapPrescription,
                id,
                doctorId(session)
            )
            : jdbc.query(
                "SELECT * FROM Prescription WHERE Prescription_ID = ?",
                this::mapPrescription,
                id
            );

        if (prescriptions.isEmpty()) {
            throw new ResponseStatusException(
                HttpStatus.NOT_FOUND, "Prescription not found"
            );
        }

        return prescriptions.get(0);
    }

    // POST new prescription
    @PostMapping
    public String addPrescription(
        @RequestBody PrescriptionRequest prescription,
        HttpSession session
    ) {
        DateTimeRules.validateNotAfterToday(
            prescription.prescriptionDate(), "Prescription date"
        );
        int doctorId = isDoctor(session)
            ? doctorId(session)
            : prescription.doctorId();
        if (isDoctor(session)) {
            validateDoctorPatient(doctorId, prescription.patientId());
        }
        Integer nextPrescriptionId = jdbc.queryForObject(
            "SELECT NVL(MAX(Prescription_ID), 0) + 1 FROM Prescription",
            Integer.class
        );
        jdbc.update(
            "INSERT INTO Prescription " +
            "(Prescription_ID, Patient_ID, Doctor_ID, Prescription_Date) " +
            "VALUES (?, ?, ?, ?)",
            nextPrescriptionId,
            prescription.patientId(),
            doctorId,
            Date.valueOf(prescription.prescriptionDate())
        );

        return "Prescription added successfully";
    }

    // PUT update prescription
    @PutMapping("/{id}")
    public String updatePrescription(
        @PathVariable int id,
        @RequestBody PrescriptionRequest prescription,
        HttpSession session
    ) {
        DateTimeRules.validateNotAfterToday(
            prescription.prescriptionDate(), "Prescription date"
        );
        if (isDoctor(session)) {
            int doctorId = doctorId(session);
            requireOwnPrescription(id, doctorId);
            validateDoctorPatient(doctorId, prescription.patientId());
            int rows = jdbc.update(
                "UPDATE Prescription SET Patient_ID = ?, Prescription_Date = ? " +
                "WHERE Prescription_ID = ? AND Doctor_ID = ?",
                prescription.patientId(),
                Date.valueOf(prescription.prescriptionDate()),
                id,
                doctorId
            );
            if (rows == 0) {
                throw new ResponseStatusException(
                    HttpStatus.NOT_FOUND, "Prescription not found"
                );
            }
            return "Prescription updated successfully";
        }

        int rows = jdbc.update(
            "UPDATE Prescription " +
            "SET Patient_ID = ?, Doctor_ID = ?, Prescription_Date = ? " +
            "WHERE Prescription_ID = ?",
            prescription.patientId(),
            prescription.doctorId(),
            Date.valueOf(prescription.prescriptionDate()),
            id
        );

        if (rows == 0) {
            throw new ResponseStatusException(
                HttpStatus.NOT_FOUND, "Prescription not found"
            );
        }

        return "Prescription updated successfully";
    }

    // DELETE prescription
    @DeleteMapping("/{id}")
    public String deletePrescription(
            @PathVariable int id, HttpSession session) {
        int doctorId = isDoctor(session) ? doctorId(session) : 0;
        if (isDoctor(session)) {
            requireOwnPrescription(id, doctorId);
        }

        Integer medicineCount = jdbc.queryForObject(
            "SELECT COUNT(*) FROM Prescription_Medicine " +
            "WHERE Prescription_ID = ?",
            Integer.class,
            id
        );

        if (medicineCount != null && medicineCount > 0) {
            throw new ResponseStatusException(
                HttpStatus.CONFLICT,
                "Cannot delete prescription because prescribed medicines are linked to it."
            );
        }

        int rows = jdbc.update(
            isDoctor(session)
                ? "DELETE FROM Prescription WHERE Prescription_ID = ? AND Doctor_ID = ?"
                : "DELETE FROM Prescription WHERE Prescription_ID = ?",
            isDoctor(session) ? new Object[]{id, doctorId} : new Object[]{id}
        );

        if (rows == 0) {
            throw new ResponseStatusException(
                HttpStatus.NOT_FOUND, "Prescription not found"
            );
        }

        return "Prescription deleted successfully";
    }

    private Prescription mapPrescription(
            java.sql.ResultSet rs, int rowNum) throws java.sql.SQLException {
        return new Prescription(
            rs.getInt("PRESCRIPTION_ID"),
            rs.getInt("PATIENT_ID"),
            rs.getInt("DOCTOR_ID"),
            rs.getDate("PRESCRIPTION_DATE").toLocalDate()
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

    private void validateDoctorPatient(int doctorId, Integer patientId) {
        Integer assigned = jdbc.queryForObject(
            "SELECT COUNT(*) FROM Appointment WHERE Doctor_ID = ? AND Patient_ID = ?",
            Integer.class,
            doctorId,
            patientId
        );
        if (assigned == null || assigned == 0) {
            throw new ResponseStatusException(
                HttpStatus.FORBIDDEN,
                "Doctors can prescribe only for patients with an assigned appointment."
            );
        }
    }

    private void requireOwnPrescription(int prescriptionId, int doctorId) {
        Integer count = jdbc.queryForObject(
            "SELECT COUNT(*) FROM Prescription WHERE Prescription_ID = ? AND Doctor_ID = ?",
            Integer.class,
            prescriptionId,
            doctorId
        );
        if (count == null || count == 0) {
            throw new ResponseStatusException(
                HttpStatus.NOT_FOUND, "Prescription not found"
            );
        }
    }

    // Prescription response
    public record Prescription(
        int prescriptionId,
        int patientId,
        int doctorId,
        java.time.LocalDate prescriptionDate
    ) {}

    // Prescription request
    public record PrescriptionRequest(
        Integer prescriptionId,
        Integer patientId,
        Integer doctorId,
        java.time.LocalDate prescriptionDate
    ) {}
}
