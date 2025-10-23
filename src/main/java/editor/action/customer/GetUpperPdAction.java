package editor.action.customer;

import editor.action.Action;
import editor.dao.ProductsDAO;
import mybatis.vo.ProductsVO;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

public class GetUpperPdAction implements Action {
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        String ct_upper = request.getParameter("ct_upper");
        System.out.println("ct_upper = " + ct_upper);
        ProductsVO[] ar = ProductsDAO.getUPperPd(ct_upper);
        request.setAttribute("ar", ar);
        request.setAttribute("ct_upper", ct_upper);
        return "/template/Upper_products.jsp";
    }
}
