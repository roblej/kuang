package editor.dao;

import mybatis.service.FactoryService;
import mybatis.vo.AdminVO;
import mybatis.vo.BoardVO;
import mybatis.vo.BoardWithAdminVO;
import mybatis.vo.MembersVO;
import org.apache.ibatis.session.SqlSession;
import org.apache.ibatis.session.SqlSessionFactory;

import java.util.Arrays;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class BoardDAO {
    //게시물 카테고리0 = 공지사항 목록 가져오기
    public static List<BoardVO> getGBoard(int bd_category){
        SqlSession ss = FactoryService.getFactory().openSession();
        List<BoardVO> g_list = ss.selectList("board.g_list", bd_category);
        ss.close();
        return g_list;
    }

    //공지사항 정보 가져오기
    public static BoardVO getNotice(String bd_idx){
        SqlSession ss = null;
        BoardVO vo = null;
        try{
            ss = FactoryService.getFactory().openSession();
            vo = ss.selectOne("board.getNotice", bd_idx);
        } finally {
            if(ss != null){
                ss.close();
            }
        }
        return vo;
    }

    //공지사항 추가
    public static int add(String bd_ad_idx, String bd_subject, String bd_content, String bd_img, String bd_ip){
        int cnt = 0;
        SqlSession ss = FactoryService.getFactory().openSession();
        try{
            Map<String, Object> map = new HashMap<>();
            map.put("bd_ad_idx", bd_ad_idx);
            map.put("bd_subject", bd_subject);
            map.put("bd_content", bd_content);
            map.put("bd_img", bd_img);
            map.put("bd_ip", bd_ip);

            cnt = ss.insert("board.add", map);

            ss.commit();
        } catch (Exception e) {
            ss.rollback();
            e.printStackTrace();
        } finally {
            ss.close();
        }
        return cnt;
    }
    // 검색용 메서드
    public static List<BoardVO> searchnotice(String searchType, String keyword, int bd_category) {
        SqlSession ss = null;
        List<BoardVO> list = null;
        try {
            ss = FactoryService.getFactory().openSession();
            Map<String, String> params = new HashMap<>();
            params.put("type", searchType);
            params.put("keyword", "%" + keyword + "%");
            params.put("bd_category", String.valueOf(bd_category));
            list = ss.selectList("board.search", params);
        } finally {
            if (ss != null) {
                ss.close();
            }
        }
        return list;
    }

    //골지사항 수정
    public static int update(String bd_idx,String bd_subject,String bd_content, String fname) {
        SqlSession ss = null;
        int cnt = 0;
        try {
            ss = FactoryService.getFactory().openSession();
            Map<String, Object> map = new HashMap<>();
            map.put("bd_idx", bd_idx);
            map.put("bd_subject", bd_subject);
            map.put("bd_content", bd_content);
            map.put("bd_img", fname);
            cnt = ss.update("board.update", map);
            if(cnt > 0){
                ss.commit();
            }else{
                ss.rollback();
            }
        } finally {
            if (ss != null) {
                ss.close();
            }
        }
        return cnt;
    }

    //공지 삭제
    public static void delNotice(String[] db_ids){

        SqlSession ss=null;
        try {
            ss=FactoryService.getFactory().openSession();
            ss.update("board.delNotice", Arrays.asList(db_ids));
            ss.commit();
        }finally {
            if (ss !=null)
                ss.close();
        }
    }

    //공지 페이징 작업
    public static int getNoticeCount(){
        SqlSession ss = FactoryService.getFactory().openSession();
        int cnt = ss.selectOne("board.totalCount");
        ss.close();
        return cnt;
    }

    public static List<BoardWithAdminVO> getNoticePage(int start, int pageSize){
        List<BoardWithAdminVO> list;
        SqlSession ss = FactoryService.getFactory().openSession();
        Map<String, Object> map = new HashMap<>();
        map.put("start", start);
        map.put("pageSize", pageSize);

        list = ss.selectList("board.PagedNotice", map);
        ss.close();
        return list;

    }

    //검색했을때 페이지 처리를 위한 쿼리임
    public static List<BoardWithAdminVO> searchPagedNotice(String searchType, String keyword, int start, int pageSize) {
        SqlSession ss = FactoryService.getFactory().openSession();
        List<BoardWithAdminVO> list;

        try {
            Map<String, Object> param = new HashMap<>();
            param.put("type", searchType);
            param.put("keyword", "%" + keyword + "%");
            param.put("start", start);
            param.put("pageSize", pageSize);

            list = ss.selectList("board.searchPagedNotice", param);
        } finally {
            ss.close();
        }

        return list;
    }

    public static int countSearchedNotice(String searchType, String keyword) {
        SqlSession ss = FactoryService.getFactory().openSession();
        int count;

        try {
            Map<String, Object> param = new HashMap<>();
            param.put("type", searchType);
            param.put("keyword", "%" + keyword + "%");

            count = ss.selectOne("board.countSearchedNotice", param);
        } finally {
            ss.close();
        }

        return count;
    }

    public static List<BoardVO> PageFaq(int start, int pageSize){
        List<BoardVO> list;
        SqlSession ss = FactoryService.getFactory().openSession();
        Map<String, Object> map = new HashMap<>();
        map.put("start", start);
        map.put("pageSize", pageSize);

        list = ss.selectList("board.Pagedfaq", map);
        ss.close();
        return list;
    }

    public static int faqCount(){
        SqlSession ss = FactoryService.getFactory().openSession();
        int cnt = ss.selectOne("board.faqCount");
        ss.close();
        return cnt;
    }

    public static List<BoardVO> searchPagedfaq(String searchType, String keyword, int start, int pageSize) {
        SqlSession ss = FactoryService.getFactory().openSession();
        List<BoardVO> list;

        try {
            Map<String, Object> param = new HashMap<>();
            param.put("type", searchType);
            param.put("keyword", "%" + keyword + "%");
            param.put("start", start);
            param.put("pageSize", pageSize);

            list = ss.selectList("board.searchPagedfaq", param);
        } finally {
            ss.close();
        }

        return list;
    }

    public static int countSearchedfaq(String searchType, String keyword) {
        SqlSession ss = FactoryService.getFactory().openSession();
        int count;

        try {
            Map<String, Object> param = new HashMap<>();
            param.put("type", searchType);
            param.put("keyword", "%" + keyword + "%");

            count = ss.selectOne("board.countSearchedfaq", param);
        } finally {
            ss.close();
        }

        return count;
    }

    //공지사항 추가
    public static int faqadd(String bd_ad_idx, String bd_subject, String bd_content, String bd_faq, String bd_img, String bd_ip){
        int cnt = 0;
        SqlSession ss = FactoryService.getFactory().openSession();
        try{
            Map<String, Object> map = new HashMap<>();
            map.put("bd_ad_idx", bd_ad_idx);
            map.put("bd_subject", bd_subject);
            map.put("bd_content", bd_content);
            map.put("bd_img", bd_img);
            map.put("bd_ip", bd_ip);
            map.put("bd_faq", bd_faq);

            cnt = ss.insert("board.faqadd", map);

            ss.commit();
        } catch (Exception e) {
            ss.rollback();
            e.printStackTrace();
        } finally {
            ss.close();
        }
        return cnt;
    }

    //faq 삭제
    public static void delfaq(String[] db_ids){

        SqlSession ss=null;
        try {
            ss=FactoryService.getFactory().openSession();
            ss.update("board.delfaq", Arrays.asList(db_ids));
            ss.commit();
        }finally {
            if (ss !=null)
                ss.close();
        }
    }

    public static List<BoardVO> getflist(){
        SqlSession ss = FactoryService.getFactory().openSession();
        List<BoardVO> g_list = ss.selectList("board.f_list");
        ss.close();
        return g_list;
    }

    public static List<BoardVO> getFaqsByBdFaq(String bd_faq) {
        SqlSession ss = null;
        List<BoardVO> list = null;
        try {
            ss = FactoryService.getFactory().openSession();
            list = ss.selectList("board.getFaqsByBdFaq", bd_faq);
        } finally {
            if (ss != null) {
                ss.close();
            }
        }
        return list;
    }

    public static List<String> getDistinctFaqCategories() {
        SqlSession ss = null;
        List<String> categories = null;
        try {
            ss = FactoryService.getFactory().openSession();
            categories = ss.selectList("board.getDistinctFaqCategories");
        } finally {
            if (ss != null) {
                ss.close();
            }
        }
        return categories;
    }

    //골지사항 수정
    public static int faqupdate(String bd_idx, String bd_subject, String bd_content, String bd_faq, String fname) {
        SqlSession ss = null;
        int cnt = 0;
        try {
            ss = FactoryService.getFactory().openSession();
            Map<String, Object> map = new HashMap<>();
            map.put("bd_idx", bd_idx);
            map.put("bd_subject", bd_subject);
            map.put("bd_content", bd_content);
            map.put("bd_faq", bd_faq);
            map.put("bd_img", fname);
            cnt = ss.update("board.faqupdate", map);
            if(cnt > 0){
                ss.commit();
            }else{
                ss.rollback();
            }
        } finally {
            if (ss != null) {
                ss.close();
            }
        }
        return cnt;
    }
    public static List<BoardVO> getNoticesAndEvents() {
        // factory는 기존에 사용하시던SqlSessionFactory 입니다.
        SqlSession ss = FactoryService.getFactory().openSession();
        List<BoardVO> list =
        ss.selectList("board.noticesAndEvents");
        ss.close();
        return list;
        }

    public static int getEventCount(){
        SqlSession ss = FactoryService.getFactory().openSession();
        int cnt = ss.selectOne("board.eventCount");
        ss.close();
        return cnt;
    }

    public static List<BoardVO> getEventPage(int start, int pageSize){
        List<BoardVO> list;
        SqlSession ss = FactoryService.getFactory().openSession();
        Map<String, Object> map = new HashMap<>();
        map.put("start", start);
        map.put("pageSize", pageSize);

        list = ss.selectList("board.PagedEvent", map);
        ss.close();
        return list;
    }

}
