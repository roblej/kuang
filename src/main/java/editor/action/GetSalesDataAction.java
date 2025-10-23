package editor.action;

import com.google.gson.Gson;
import editor.dao.OrdersDAO;
import mybatis.dto.SalesDataDTO;
import mybatis.vo.AdminVO;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.List;

public class GetSalesDataAction implements Action {
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        String queryType = request.getParameter("queryType");
        String year = request.getParameter("year");
        String month = request.getParameter("month");
        String day = request.getParameter("day");

        HttpSession session = request.getSession();
        AdminVO admin = (AdminVO) session.getAttribute("admin");
        String brandName = admin.getAd_brand_name();
        List<SalesDataDTO> salesData = null;

        if ("yearly".equals(queryType)) {
            salesData = OrdersDAO.getSalesByYear(brandName, year);
            System.out.println(salesData.size());
        } else if ("monthly".equals(queryType)) {
            salesData = OrdersDAO.getSalesByMonth(brandName, year, month);
        } else {
            String date = year + "-" + String.format("%02d", Integer.parseInt(month)) + "-" + String.format("%02d", Integer.parseInt(day));
            salesData = OrdersDAO.getSalesByDay(brandName, date);
        }

        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");

        try (PrintWriter out = response.getWriter()) {
            Gson gson = new Gson();
            String json = gson.toJson(salesData);
            System.out.println(json);
            out.print(json);
            out.flush();
        } catch (IOException e) {
            e.printStackTrace();
        }

        return null; // AJAX call, no view to forward to
    }
}
