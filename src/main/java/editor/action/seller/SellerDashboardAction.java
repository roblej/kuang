package editor.action.seller;

import editor.action.Action;
import editor.dao.OrdersDAO;
import editor.dao.OrdersItemDAO;
import mybatis.vo.AdminVO;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.HashMap;
import java.util.Map;

public class SellerDashboardAction implements Action {
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        HttpSession session = request.getSession();
        AdminVO admin = (AdminVO) session.getAttribute("admin");
        if (admin == null) {
            return "/admin/Admin_Login.jsp";
        }
        String bname  =admin.getAd_brand_name();
        Map<String,Object> map = new HashMap<>();
        map.put("bname",bname);

        // 오늘 날짜와 이번 달 1일 구하기
        LocalDate today = LocalDate.now();
        LocalDate firstDayOfMonth = today.withDayOfMonth(1);

        // 날짜 포맷 지정
        DateTimeFormatter formatter = DateTimeFormatter.ofPattern("yyyy-MM-dd");

        // map에 startDate와 endDate 추가
        map.put("startDate", firstDayOfMonth.format(formatter));
        map.put("endDate", today.format(formatter));

        int totalSales = Math.toIntExact(OrdersItemDAO.getTotalSales(map));
        int orderCount = OrdersDAO.getOrderCount(bname);
        int deli_pre_count = OrdersItemDAO.getDeliStatus(bname,0);
        int deli_post_count = OrdersItemDAO.getDeliStatus(bname,1);

        request.getSession().setAttribute("totalSales", totalSales);
        request.getSession().setAttribute("orderCount", orderCount);
        request.getSession().setAttribute("deli_pre_count", deli_pre_count);
        request.getSession().setAttribute("deli_post_count", deli_post_count);
        request.setAttribute("contentPage", "/seller/seller_main.jsp");
        return "/seller/Seller_dashboard.jsp";
    }
}
