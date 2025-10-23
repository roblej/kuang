package editor.action.customer;

import com.google.gson.Gson;
import editor.action.Action;
import editor.dao.CommDAO;
import mybatis.vo.CommExtVO;
import org.json.JSONArray;
import org.json.JSONException;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.util.List;

public class StyleAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        try {
            //스타일 리뷰 전부 가져옴
            List<CommExtVO> styleList = CommDAO.getStyleList();
            if (styleList != null) {
                for (CommExtVO vo : styleList) {
                    //첫번째 이미지만 뷰에 보이게 하기위해 firstImageUrl 생성
                    String cmImgUrlJson = vo.getCm_img_url();
                    String firstImageUrl = "";

                    if (cmImgUrlJson != null && !cmImgUrlJson.isEmpty() && !cmImgUrlJson.equals("[]")) {
                        try {
                            JSONArray jsonArray = new JSONArray(cmImgUrlJson);
                            if (jsonArray.length() > 0) {
                                firstImageUrl = jsonArray.getString(0);
                            }
                        } catch (JSONException e) {
                            firstImageUrl = cmImgUrlJson;
                        }
                    }
                    vo.setFirstCmImgUrl(firstImageUrl);
                }
            }
            request.setAttribute("styleListJson", new Gson().toJson(styleList));
        } catch (Exception e) {
            e.printStackTrace();
            System.err.println("StyleAction에서 예외 발생: " + e.getMessage());
        }
        return "/style/style.jsp";
    }
}
