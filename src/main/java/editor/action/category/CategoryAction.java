package editor.action.category;
import editor.action.Action;
import editor.dao.CategoryDAO;
import mybatis.vo.CategoryVO;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.util.List;

public class CategoryAction implements Action {
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        System.out.println("CategoryAction: execute() 호출됨.");
        List<CategoryVO> c_list = CategoryDAO.geAlltCT();
        if (c_list != null && !c_list.isEmpty()) {
            System.out.println("CategoryAction: " + c_list.size() + "개의 카테고리 가져옴."); // 디버깅 라인
            for (CategoryVO vo : c_list) {
                System.out.println("  상위 카테고리: " + vo.getCt_upper());
                if (vo.getLowerList() != null) {
                    System.out.println("    하위 카테고리 수: " + vo.getLowerList().size());
                }
            }
        } else {
            System.out.println("CategoryAction: 가져온 카테고리가 없거나 c_list가 null/비어있음."); // 디버깅 라인
        }
        request.setAttribute("category", c_list);
        return "template/header.jsp";
    }
}

