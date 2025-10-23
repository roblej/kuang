package editor.filter;

import javax.servlet.*;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

public class Utf8Filter implements Filter {
    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        if (response instanceof HttpServletResponse && request instanceof HttpServletRequest) {
            HttpServletRequest req = (HttpServletRequest) request;
            HttpServletResponse res = (HttpServletResponse) response;

            String uri = req.getRequestURI();
            if (uri.endsWith(".js")) {
                res.setHeader("Content-Type", "application/javascript; charset=UTF-8");
            } else if (uri.endsWith(".css")) {
                res.setHeader("Content-Type", "text/css; charset=UTF-8");
            } else if (uri.endsWith(".json")) {
                res.setHeader("Content-Type", "application/json; charset=UTF-8");
            }
        }
        chain.doFilter(request, response);
    }
}