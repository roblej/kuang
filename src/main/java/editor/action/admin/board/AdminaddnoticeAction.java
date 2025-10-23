package editor.action.admin.board;

import com.oreilly.servlet.MultipartRequest;
import com.oreilly.servlet.multipart.DefaultFileRenamePolicy;
import editor.action.Action;
import editor.dao.BoardDAO;
import mybatis.vo.BoardVO;

import javax.servlet.ServletContext;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.File;
import java.util.List;

public class AdminaddnoticeAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {

        String viewPath = null;
        String enc_type = request.getContentType();

        if (enc_type == null || enc_type.startsWith("application")) {
            int bd_category = Integer.parseInt(request.getParameter("bd_category"));
            List<BoardVO> bvo = BoardDAO.getGBoard(bd_category);

            request.setAttribute("bvo", bvo);
            request.setAttribute("bd_category", bd_category);
            request.setAttribute("contentPage", "/admin/notice_write.jsp");
            viewPath = "/template/Admin_template.jsp";
        }else if (enc_type.startsWith("multipart")) {
            try{
                ServletContext application = request.getServletContext();
                String realPath = application.getRealPath("/Notice_img");

                MultipartRequest mr = new MultipartRequest(request, realPath, 1024 * 1024 * 5, "utf-8", new DefaultFileRenamePolicy());

                String bd_ad_idx = mr.getParameter("bd_ad_idx");
                String bd_subject = mr.getParameter("bd_subject");
                String bd_content = mr.getParameter("bd_content");
                String bd_ip = request.getRemoteAddr();
                int bd_category = Integer.parseInt(mr.getParameter("bd_category"));

                File f = mr.getFile("file");
                String fname = (f != null) ? f.getName() : null;
                BoardDAO.add(bd_ad_idx, bd_subject, bd_content, fname, bd_ip);

                List<BoardVO> b_list = BoardDAO.getGBoard(bd_category);
                request.setAttribute("b_list", b_list);
                request.setAttribute("contentPage", "/admin/notice_write.jsp");
                viewPath = "Controller?type=noticemanage&bd_category=0";
            }catch (Exception e) {
                e.printStackTrace();
            }
        }

        return viewPath;
    }
}
