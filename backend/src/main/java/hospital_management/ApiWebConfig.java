package hospital_management;

import org.springframework.context.annotation.Configuration;
import org.springframework.web.servlet.config.annotation.InterceptorRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

@Configuration
public class ApiWebConfig implements WebMvcConfigurer {

    private final ApiRoleInterceptor apiRoleInterceptor;

    public ApiWebConfig(ApiRoleInterceptor apiRoleInterceptor) {
        this.apiRoleInterceptor = apiRoleInterceptor;
    }

    @Override
    public void addInterceptors(InterceptorRegistry registry) {
        registry.addInterceptor(apiRoleInterceptor).addPathPatterns("/api/**");
    }
}
