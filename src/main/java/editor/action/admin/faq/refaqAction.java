package editor.action.admin.faq;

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

public class refaqAction implements Action {
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        String viewPath = null;
        String enc_type = request.getContentType();

        if (request.getMethod().equalsIgnoreCase("POST")) {
            try{
                ServletContext application = request.getServletContext();
                String realPath = application.getRealPath("/Notice_img");
                System.out.println("Image upload realPath: " + realPath);

                MultipartRequest mr = new MultipartRequest(request, realPath, 1024 * 1024 * 5, "utf-8", new DefaultFileRenamePolicy());

                String bd_idx = mr.getParameter("bd_idx");
                String bd_subject = mr.getParameter("bd_subject");
                String bd_content = mr.getParameter("bd_content");
                String bd_faq = mr.getParameter("bd_faq");

                File f = mr.getFile("file");
                String fname = (f != null) ? f.getName() : null;
                BoardDAO.faqupdate(bd_idx, bd_subject, bd_content, bd_faq, fname);

                response.sendRedirect("Controller?type=faqmanage");
                return ""; // 컨트롤러가 포워딩하지 않도록 빈 문자열 반환
            }catch (Exception e) {
                e.printStackTrace();
            }
        }

        return viewPath;
    }
}
