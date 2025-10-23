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

public class faqWriteAction implements Action {
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        String viewPath = null;
        String enc_type = request.getContentType();

        if (enc_type == null || enc_type.startsWith("application")) {
            List<String> faqCategories = BoardDAO.getDistinctFaqCategories();
            request.setAttribute("faqCategories", faqCategories); // Add this line
            request.setAttribute("contentPage", "/admin/faq_write.jsp");
            viewPath = "/template/Admin_template.jsp";
        }else if (enc_type.startsWith("multipart")) {
            try{
                ServletContext application = request.getServletContext();
                String realPath = application.getRealPath("/Notice_img");
                System.out.println("Image upload realPath: " + realPath);

                MultipartRequest mr = new MultipartRequest(request, realPath, 1024 * 1024 * 5, "utf-8", new DefaultFileRenamePolicy());

                String bd_ad_idx = mr.getParameter("bd_ad_idx");
                String bd_subject = mr.getParameter("bd_subject");
                String bd_content = mr.getParameter("bd_content");
                String bd_faq = mr.getParameter("bd_faq");
                String bd_ip = request.getRemoteAddr();

                File f = mr.getFile("file");
                String fname = (f != null) ? f.getName() : null;
                BoardDAO.faqadd(bd_ad_idx, bd_subject, bd_content, bd_faq, fname, bd_ip);

                request.setAttribute("contentPage", "/admin/faq_write.jsp");
                viewPath = "Controller?type=faqmanage";
            }catch (Exception e) {
                e.printStackTrace();
            }
        }

        return viewPath;
    }
}
