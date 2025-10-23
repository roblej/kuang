package editor.action.seller;

import editor.action.Action;
import editor.dao.ProductsDAO;
import editor.dao.StockDAO;
import mybatis.service.FactoryService;
import mybatis.vo.AdminVO;
import org.apache.ibatis.session.SqlSession;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

public class DeleteProductAction  implements Action {
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        HttpSession session = request.getSession();
        AdminVO admin = (AdminVO) session.getAttribute("admin");
        if (admin == null) {
            return "/admin/Admin_Login.jsp";
        }
        String pd_idx = request.getParameter("pd_idx");

        int cnt = ProductsDAO.deleteProduct(pd_idx);
        if (cnt > 0) {
            int cnt2 = StockDAO.deleteStock(pd_idx);
            if (cnt2 > 0) {
                System.out.println("삭제완료");
            }else  {
                System.out.println("삭제실패");
            }
        }

        return "/Controller?type=sellerProductView";

    }
}
