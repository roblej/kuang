package editor.action.admin.board;

import editor.action.Action;
import editor.dao.BoardDAO;

import mybatis.vo.BoardVO;


import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;


public class AdminNoticeDetailAction implements Action {
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        //클릭한 상품의 idx가지고 상품 상세보기
        String viewPath = "/template/Admin_template.jsp";
        String bd_idx = request.getParameter("bd_idx");

        // 상품 정보 가져오기
        BoardVO vo = BoardDAO.getNotice(bd_idx);


        request.setAttribute("contentPage", "/admin/Renotice.jsp");
        request.setAttribute("bvo", vo);
        return viewPath;
    }
}
