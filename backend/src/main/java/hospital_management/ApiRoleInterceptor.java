package hospital_management;

import java.util.Locale;
import java.util.Set;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import org.springframework.stereotype.Component;
import org.springframework.web.servlet.HandlerInterceptor;

@Component
public class ApiRoleInterceptor implements HandlerInterceptor {

    @Override
    public boolean preHandle(
            HttpServletRequest request,
            HttpServletResponse response,
            Object handler) throws Exception {
        String path = request.getRequestURI().substring(
                request.getContextPath().length());

        if (path.startsWith("/api/auth/") || "OPTIONS".equals(request.getMethod())) {
            return true;
        }

        var session = request.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            response.sendError(HttpServletResponse.SC_UNAUTHORIZED, "Sign in is required.");
            return false;
        }

        String role = String.valueOf(session.getAttribute("role"))
                .toLowerCase(Locale.ROOT);
        String method = request.getMethod();

        if ("admin".equals(role)) {
            return true;
        }

        if ("doctor".equals(role) && session.getAttribute("doctorId") == null) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN,
                    "This doctor account is not linked to a doctor record.");
            return false;
        }

        String resource = resource(path);
        boolean allowed = switch (role) {
            case "doctor" -> doctorCan(resource, method);
            case "receptionist" -> receptionistCan(resource, method);
            default -> false;
        };

        if (!allowed) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN,
                    "Your role does not have permission to access this resource.");
            return false;
        }

        return true;
    }

    private String resource(String path) {
        String[] parts = path.split("/");
        return parts.length > 2 ? parts[2] : "";
    }

    private boolean doctorCan(String resource, String method) {
        return switch (resource) {
            case "appointments" -> Set.of("GET", "PUT").contains(method);
            case "patients", "doctors", "medicines" -> "GET".equals(method);
            case "prescriptions", "prescription-medicines" ->
                    Set.of("GET", "POST", "PUT", "DELETE").contains(method);
            default -> false;
        };
    }

    private boolean receptionistCan(String resource, String method) {
        return switch (resource) {
            case "doctors", "departments" -> "GET".equals(method);
            case "patients", "appointments", "payments" ->
                    Set.of("GET", "POST", "PUT", "DELETE").contains(method);
            default -> false;
        };
    }
}
