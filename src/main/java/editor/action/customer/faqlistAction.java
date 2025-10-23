package editor.action.customer;

import editor.action.Action;
import editor.dao.BoardDAO;
import mybatis.vo.BoardVO;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.util.List;

public class faqlistAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {

        List<BoardVO> f_list;
        String bd_faq_param = request.getParameter("bd_faq");

        if (bd_faq_param != null && !bd_faq_param.isEmpty() && !"전체".equals(bd_faq_param)) {
            f_list = BoardDAO.getFaqsByBdFaq(bd_faq_param);
        } else {
            f_list = BoardDAO.getflist();
        }
        request.setAttribute("f_list", f_list);

        List<String> faqCategories = BoardDAO.getDistinctFaqCategories();
            System.out.println("faqCategories fetched: " + faqCategories); // Add this line
            request.setAttribute("faqCategories", faqCategories);

        return "/template/faq_service.jsp";
    }
}
