package editor.action.customer;

import editor.action.Action;
import editor.dao.ProductsDAO;
import mybatis.vo.ProductsVO;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

public class GetAllpdAction implements Action {
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        ProductsVO[] ar = ProductsDAO.getAllpd();
        request.setAttribute("ar", ar);
        return "/template/all_products.jsp";
    }
}