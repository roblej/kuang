package editor.action.customer;

import com.sun.mail.imap.protocol.ID;
import editor.action.Action;
import editor.dao.PopularSearchDAO;
import editor.dao.ProductsDAO;
import editor.dao.RecentSearchDAO;
import mybatis.vo.PopularSearchVO;
import mybatis.vo.ProductsVO;
import mybatis.vo.RecentSearchVO;
import org.apache.ibatis.session.SqlSession;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import javax.sound.midi.Sequence;
import javax.swing.text.View;
import java.io.UnsupportedEncodingException;
import java.util.List;

public class SearchProductAction implements Action {
    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) {
        try {
            request.setCharacterEncoding("UTF-8");
        } catch (UnsupportedEncodingException e) {
            throw new RuntimeException(e);
        }

        String action = request.getParameter("action");

        if ("clear_recent".equals(action)) {
            return clearRecentSearches(request, response);
        } else if ("display".equals(action)) {
            return displaySearchPage(request, response);
        } else {
            // action이 없거나 "search"일 경우 기본적으로 상품 검색 수행
            return performSearch(request, response);
        }
    }

    private String displaySearchPage(HttpServletRequest request, HttpServletResponse response) {
        HttpSession session = request.getSession();
        String userId = (String) session.getAttribute("mb_idx"); // 세션에 저장된 사용자 ID 속성명

        // --- 디버깅 코드 시작 ---
        System.out.println("--- Debugging displaySearchPage ---");
        System.out.println("Session mb_idx (userId): " + userId);
        // --- 디버깅 코드 종료 ---

        if (userId != null) {
            List<RecentSearchVO> recentSearches = RecentSearchDAO.getRecentSearches(userId);

            // --- 디버깅 코드 시작 ---
            System.out.println("Recent searches found: " + (recentSearches != null ? recentSearches.size() : "null"));
            // --- 디버깅 코드 종료 ---

            request.setAttribute("recentSearches", recentSearches);
        } else {
            // --- 디버깅 코드 시작 ---
            System.out.println("User is not logged in (userId is null).");
            // --- 디버깅 코드 종료 ---
        }

        List<PopularSearchVO> popularSearches = PopularSearchDAO.getPopularKeywords(10);

        // --- 디버깅 코드 시작 ---
        System.out.println("Popular searches found: " + (popularSearches != null ? popularSearches.size() : "null"));
        System.out.println("--- End Debugging ---");
        // --- 디버깅 코드 종료 ---

        request.setAttribute("popularSearches", popularSearches);

        return "/search/search.jsp";
    }

    private String performSearch(HttpServletRequest request, HttpServletResponse response) {
        String query = request.getParameter("query");
        HttpSession session = request.getSession();
        String userId = (String) session.getAttribute("mb_idx"); // 세션에 저장된 사용자 ID 속성명

        // --- Debugging ---
        System.out.println("--- Debugging performSearch ---");
        System.out.println("Query: " + query);
        System.out.println("Session mb_idx (userId): " + userId);
        // --- End Debugging ---

        if (query != null && !query.trim().isEmpty()) {
            if (userId != null) {
                System.out.println("User is logged in. Adding to recent searches.");
                RecentSearchVO recentSearch = new RecentSearchVO();
                recentSearch.setMb_idx(userId);
                recentSearch.setRs_content(query);
                RecentSearchDAO.addRecentSearch(recentSearch);
            } else {
                System.out.println("User is not logged in. Skipping recent search save.");
            }
            System.out.println("Upserting popular keyword.");
            PopularSearchDAO.upsertPopularKeyword(query);
        }

        ProductsVO[] ar = ProductsDAO.searchProductsByName(query);
        request.setAttribute("ar", ar);
        request.setAttribute("query", query);
        return "search/searchResult.jsp";
    }

    private String clearRecentSearches(HttpServletRequest request, HttpServletResponse response) {
        HttpSession session = request.getSession();
        String userId = (String) session.getAttribute("mb_idx"); // 세션에 저장된 사용자 ID 속성명

        if (userId != null) {
            RecentSearchDAO.clearRecentSearches(userId);
        }

        // 최근 검색어 삭제 후, 다시 검색 페이지 정보들을 세팅해서 이동
        return displaySearchPage(request, response);
    }
}