package editor.action.customer;
import editor.action.Action;
import editor.dao.ProductsDAO;
import org.json.JSONArray;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;

public class ColorsBySizeAction implements Action {
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        String pdIdx = request.getParameter("pd_idx");
        String size  = request.getParameter("size");

        response.setCharacterEncoding("UTF-8");
        response.setContentType("application/json; charset=UTF-8");

        try {
            if (pdIdx == null || size == null || size.isEmpty()) {
                response.getWriter().write("[]");
                return "";
            }

            List<String> colors = ProductsDAO.findColorsBySize(pdIdx, size);
            JSONArray arr = new JSONArray(colors);
            response.getWriter().write(arr.toString());
            return "";
        } catch (Exception e) {
            System.err.println("[ColorsBySizeAction] ERROR pd_idx=" + pdIdx + ", size=" + size + ": " + e);
            try { response.getWriter().write("[]"); } catch (IOException ignore) {}
        }
        return ""; // no JSP forward; JSON already written
    }
}
