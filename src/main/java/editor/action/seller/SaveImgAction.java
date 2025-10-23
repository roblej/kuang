package editor.action.seller;

import com.oreilly.servlet.MultipartRequest;
import com.oreilly.servlet.multipart.DefaultFileRenamePolicy;
import editor.action.Action;

import javax.servlet.ServletContext;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.File;

public class SaveImgAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        //배운거랑 동일로직
        String viewPath = "/seller/saveImg.jsp";
        ServletContext application = request.getServletContext();
        String realPath = application.getRealPath("/editor_img");
        System.out.println(realPath);
        try{
            MultipartRequest mr = new MultipartRequest(request,realPath,1024*1024*5, "utf-8",new DefaultFileRenamePolicy());
            File f = mr.getFile("upload");
            String f_name = null;
            if(f!=null){
                f_name = f.getName();
                System.out.println(f_name);
                request.setAttribute("f_name",f_name);
            }

        }catch (Exception e){
            e.printStackTrace();
        }

        return viewPath;
    }
}
