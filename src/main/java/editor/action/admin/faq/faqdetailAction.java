package editor.action.admin.faq;

import editor.action.Action;
import editor.dao.BoardDAO;
import mybatis.vo.BoardVO;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.util.List;

public class faqdetailAction implements Action {
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        //클릭한 상품의 idx가지고 상품 상세보기
        String viewPath = "/template/Admin_template.jsp";
        String bd_idx = request.getParameter("bd_idx");
        List<String> faqCategories = BoardDAO.getDistinctFaqCategories();
        request.setAttribute("faqCategories", faqCategories);

        // 상품 정보 가져오기
        BoardVO vo = BoardDAO.getNotice(bd_idx);


        request.setAttribute("contentPage", "/admin/faq_detail.jsp");
        request.setAttribute("bvo", vo);
		

		
        return viewPath;
    }
}
