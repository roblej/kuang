package editor.action.customer;

import editor.action.Action;
import editor.dao.ProductsDAO;
import org.json.JSONArray;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;

public class StockByOptionAction implements Action {
    @Override
    public String execute(HttpServletRequest req, HttpServletResponse resp) {
        String pdIdx = req.getParameter("pd_idx");
        String size  = req.getParameter("size");
        String color = req.getParameter("color");
        try {
            resp.setContentType("application/json; charset=UTF-8");
            if (pdIdx == null || size == null || color == null) {
                resp.getWriter().write("{\"stock\":0}");
                return "";
            }

            int stock = ProductsDAO.getProductsStock(pdIdx, size, color);
            resp.getWriter().write("{\"stock\":" + stock + "}");
            return "";
        } catch (Exception e) {
            e.printStackTrace();
        }
        return "";
    }
}
