package editor.action.customer;

import editor.action.Action;
import editor.dao.CommDAO;
import mybatis.vo.CommVO;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

public class QnaWriteAction implements Action {
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        HttpSession session = request.getSession();
        String memberIdx = (String) session.getAttribute("mb_idx");

        if (memberIdx == null) {
            return "/Login/Login.jsp";
        }

        String content = request.getParameter("cm_content");
        String productIdx = request.getParameter("pd_idx");
        String visibleParam = request.getParameter("cm_visible");
        int isVisible = (visibleParam != null && visibleParam.equals("0")) ? 0 : 1;


        CommVO vo = new CommVO();
        vo.setCm_member_idx(memberIdx);
        vo.setCm_products_idx(productIdx);
        vo.setCm_content(content);
        vo.setCm_visible(String.valueOf(isVisible));

        CommDAO.addQnA(vo);

        return "Controller?type=productDetail&pd_idx=" + productIdx;
    }
}
