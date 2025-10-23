package editor.action.category;

import editor.action.Action;
import editor.dao.CategoryDAO;
import mybatis.vo.CategoryVO;
import org.json.JSONArray;
import org.json.JSONObject;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.List;

public class GetSubCategoriesAction implements Action {
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        //상품등록 시 서브카테고리 구별 로직
        String parentCategory = request.getParameter("ct_upper");

        List<CategoryVO> subCategories = CategoryDAO.getSubCategories(parentCategory);

        //가져온 서브카테고리를 json으로 보내기
        JSONArray jsonArray = new JSONArray();
        for (CategoryVO category : subCategories) {
            JSONObject jsonObject = new JSONObject();
            jsonObject.put("ct_lower", category.getCt_lower());
            jsonArray.put(jsonObject);
        }
        System.out.println(jsonArray.toString());
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = null;
        try {
            out = response.getWriter();
            out.print(jsonArray.toString());
            out.flush();
        } catch (IOException e) {
            throw new RuntimeException(e);
        } finally {
            if (out != null) {
                out.close();
            }
        }

        return ""; // AJAX 요청이므로 뷰를 반환하지 않음
    }
}