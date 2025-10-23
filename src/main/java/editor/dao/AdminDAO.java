package editor.dao;

import mybatis.service.FactoryService;
import mybatis.vo.AdminVO;
import mybatis.vo.MembersVO;
import org.apache.ibatis.session.SqlSession;

import java.util.Arrays;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class AdminDAO {

    public AdminVO login(String id, String pw) {
        SqlSession ss = FactoryService.getFactory().openSession();

        AdminVO vo = null;
        try {
            // 파라미터로 넘길 객체 (Map이나 VO 가능)
            AdminVO param = new AdminVO();
            param.setAd_id(id);
            param.setAd_pwd(pw);

            vo = ss.selectOne("admin.login", param);
        } finally {
            ss.close();
        }

        return vo;
    }

    // 페이징된 회원 리스트 조회
    public static List<AdminVO> PagedAdmin(int start, int pageSize) {
        SqlSession ss = FactoryService.getFactory().openSession();

        Map<String, Integer> param = new HashMap<>();
        param.put("start", start);
        param.put("pageSize", pageSize);

        List<AdminVO> list = ss.selectList("admin.PagedAdmin", param);
        ss.close();
        return list;
    }

    //페이지 처리를 위해 멤버수 체크
    public static int countAllAdmin() {
        SqlSession ss = FactoryService.getFactory().openSession();
        int count = ss.selectOne("admin.countAllAdmin");
        ss.close();
        return count;
    }

    public static List<AdminVO> searchPagedAdmin(String searchType, String keyword, int start, int pageSize) {
        SqlSession ss = FactoryService.getFactory().openSession();
        List<AdminVO> list;

        try {
            Map<String, Object> param = new HashMap<>();
            param.put("type", searchType);
            param.put("keyword", "%" + keyword + "%");
            param.put("start", start);
            param.put("pageSize", pageSize);

            list = ss.selectList("admin.searchPagedAdmin", param);
        } finally {
            ss.close();
        }

        return list;
    }

    //검색했을때 검색결과의 인원수 체크용 쿼리
    public static int countSearchedAdmin(String searchType, String keyword) {
        SqlSession ss = FactoryService.getFactory().openSession();
        int count;

        try {
            Map<String, Object> param = new HashMap<>();
            param.put("type", searchType);
            param.put("keyword", "%" + keyword + "%");

            count = ss.selectOne("admin.countSearchedAdmin", param);
        } finally {
            ss.close();
        }

        return count;
    }

    public static int insertAdmin(Map<String, String> map) {
        SqlSession ss = FactoryService.getFactory().openSession();
        int result =ss.insert("admin.insert", map);
        ss.commit();
        ss.close();
        return result;
    }

    public static int updateAdRankAndStatus(String ad_idx, String ad_rank, String ad_status) {
        SqlSession ss = null;
        int result = 0;

        try {
            ss = FactoryService.getFactory().openSession();
            Map<String, String> map = new HashMap<>();
            map.put("ad_idx", ad_idx);
            map.put("ad_rank", ad_rank);
            map.put("ad_status", ad_status);

            result = ss.update("admin.updateAdRankAndStatus", map);
            ss.commit();
        } finally {
            if (ss != null)
                ss.close();
        }

        return result;
    }

    public static boolean isDuplicateAdId(String ad_id) {
        SqlSession ss = FactoryService.getFactory().openSession();
        Integer result = ss.selectOne("members.checkDuplicateId", ad_id);
        System.out.println("조회"+result);
        ss.close();
        //결과 유효성 검사
        return result != null && result > 0;
    }

    public static void deleteAdmin(String[] ids){

        SqlSession ss=null;
        try {
            ss=FactoryService.getFactory().openSession();
            ss.update("admin.deleteAdmin", Arrays.asList(ids));
            ss.commit();
        }finally {
            if (ss !=null)
                ss.close();
        }
    }
}
