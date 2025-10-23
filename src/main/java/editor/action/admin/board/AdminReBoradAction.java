package editor.action.admin.board;

import com.oreilly.servlet.MultipartRequest;
import com.oreilly.servlet.multipart.DefaultFileRenamePolicy;
import editor.action.Action;
import editor.dao.BoardDAO;
import mybatis.vo.BoardVO;


import javax.servlet.ServletContext;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.File;
import java.util.List;

public class AdminReBoradAction implements Action {
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        String viewPath = null;
        String enc_type = request.getContentType();

        if (enc_type == null || !enc_type.startsWith("multipart")) {
            // GET 요청 또는 multipart가 아닌 경우 (수정 페이지 보여주기)
            String bd_idx = request.getParameter("bd_idx");
            BoardVO bvo = BoardDAO.getNotice(bd_idx);
            request.setAttribute("bvo", bvo);
            request.setAttribute("contentPage", "/admin/Renotice.jsp");
            viewPath = "/template/Admin_template.jsp";

        } else { // POST 요청 (수정 내용 저장)
            try {
                ServletContext application = request.getServletContext();
                String realPath = application.getRealPath("/Notice_img");
                MultipartRequest mr = new MultipartRequest(request, realPath, 1024 * 1024 * 5, "utf-8", new DefaultFileRenamePolicy());

                String bd_idx = mr.getParameter("bd_idx");
                String bd_subject = mr.getParameter("bd_subject");
                String bd_content = mr.getParameter("bd_content");
                String bd_category = mr.getParameter("bd_category");

                File f = mr.getFile("file");
                String fname = (f != null) ? f.getName() : mr.getParameter("existing_fname");

                BoardDAO.update(bd_idx, bd_subject, bd_content, fname);

                response.sendRedirect("Controller?type=noticemanage&bd_category=" + bd_category);
                return ""; // 컨트롤러가 포워딩하지 않도록 빈 문자열 반환

            } catch (Exception e) {
                e.printStackTrace();
            }
        }
        return viewPath;
    }
}
