package hospital_management;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.time.format.DateTimeFormatter;
import java.time.format.DateTimeParseException;
import java.util.Locale;

import org.springframework.http.HttpStatus;
import org.springframework.web.server.ResponseStatusException;

final class DateTimeRules {

    private static final DateTimeFormatter LEGACY_TIME_FORMAT =
        DateTimeFormatter.ofPattern("h:mm a", Locale.ENGLISH);
    private static final DateTimeFormatter FORM_TIME_FORMAT =
        DateTimeFormatter.ofPattern("HH:mm", Locale.ROOT);

    private DateTimeRules() {}

    static void validateNotAfterToday(LocalDate date, String fieldName) {
        validateNotAfterToday(date, fieldName, LocalDate.now());
    }

    static void validateNotAfterToday(
            LocalDate date, String fieldName, LocalDate today) {
        if (date == null) {
            throw new ResponseStatusException(
                HttpStatus.BAD_REQUEST, fieldName + " is required."
            );
        }
        if (date.isAfter(today)) {
            throw new ResponseStatusException(
                HttpStatus.BAD_REQUEST, fieldName + " cannot be in the future."
            );
        }
    }

    static String validateAppointment(
            LocalDate date, String time, String status) {
        return validateAppointment(date, time, status, LocalDateTime.now());
    }

    static String validateAppointment(
            LocalDate date, String time, String status, LocalDateTime now) {
        if (date == null) {
            throw new ResponseStatusException(
                HttpStatus.BAD_REQUEST, "Appointment date is required."
            );
        }
        if (time == null || time.isBlank()) {
            throw new ResponseStatusException(
                HttpStatus.BAD_REQUEST, "Appointment time is required."
            );
        }
        if (status == null || status.isBlank()) {
            throw new ResponseStatusException(
                HttpStatus.BAD_REQUEST, "Appointment status is required."
            );
        }

        LocalTime appointmentTime = parseAppointmentTime(time);

        String normalizedStatus = switch (status.trim().toLowerCase(Locale.ROOT)) {
            case "scheduled" -> "Scheduled";
            case "completed" -> "Completed";
            case "cancelled" -> "Cancelled";
            default -> throw new ResponseStatusException(
                HttpStatus.BAD_REQUEST, "Appointment status is invalid."
            );
        };

        LocalDateTime appointmentDateTime =
            LocalDateTime.of(date, appointmentTime);
        if ("Scheduled".equals(normalizedStatus)
                && appointmentDateTime.isBefore(now)) {
            throw new ResponseStatusException(
                HttpStatus.BAD_REQUEST,
                "A scheduled appointment cannot be in the past."
            );
        }
        if ("Completed".equals(normalizedStatus)
                && appointmentDateTime.isAfter(now)) {
            throw new ResponseStatusException(
                HttpStatus.BAD_REQUEST,
                "An appointment cannot be completed before its date and time."
            );
        }

        return normalizedStatus;
    }

    static String formatAppointmentTime(String time) {
        return parseAppointmentTime(time).format(FORM_TIME_FORMAT);
    }

    private static LocalTime parseAppointmentTime(String time) {
        String normalizedTime = time.trim();
        try {
            return LocalTime.parse(normalizedTime);
        } catch (DateTimeParseException ignored) {
            try {
                return LocalTime.parse(normalizedTime, LEGACY_TIME_FORMAT);
            } catch (DateTimeParseException exception) {
                throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST,
                    "Appointment time must be a valid time."
                );
            }
        }
    }
}
