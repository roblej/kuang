package editor.filter;

import javax.servlet.*;
import javax.servlet.http.*;
import java.io.IOException;
import java.util.Arrays;
import java.util.HashSet;
import java.util.Set;

/**
 * 관리자 및 판매자 백오피스 인증 필터
 * 백오피스 type이면 세션에 admin/ad_idx 필수없으면 안됨 로그인액션에 구현해서
 * 정상적이면 들어가야함
 * ad_rank=1(관리자)만 접근 가능한 관리자 전용 type과 판매자 구분
 */
public class AdminAuthFilter implements Filter {

    // 로그인 없이 접근 허용 (관리자 로그인쪽)
    private static final Set<String> PUBLIC_TYPES = new HashSet<>(Arrays.asList(
            "admin",        // ShowAdminLoginAction
            "adminLogin"    // AdminLoginAction
    ));

    // 백 오피스(관리자/판매자) 보호 대상 type 전체
    private static final Set<String> BACKOFFICE_TYPES = new HashSet<>(Arrays.asList(
            // 관리자/판매자 대시보드
            "adminhome",
            "Adminmanage",
            "sellerDashboard",

            // 관리자 : 회원/관리자 관리
            "membermanage", "ajaxMemberInsert", "ajaxMemberUpdate",
            "checkDuplicate", "deleteMembers", "saveMemo", "loadMemo",
            "deletedmembermanage",
            "ajaxAdminInsert", "checkDuplicateAdmin", "ajaxAdminUpdate",
            "deleteAdmin", "saveadMemo", "loadadMemo",

            // 관리자 : 쿠폰 정책
            "couponmanage", "couponpolicyinsert", "couponpolicydelete",
            "couponpolicyupdate", "couponpolicysearch",

            // 관리자 : 공지/ FAQ / 1:1
            "noticemanage", "noticeSearch", "noticeWrite", "delNotice",
            "noticedetail", "renotice",
            "faqmanage", "faqWrite", "delfaq", "refaq", "faqdetail",
            "onetomanage", "updateoneto", "reOneTo",

            // 판매자 영역
            "sellerProductView", "sellerProductWrite", "sellerProductRewrite",
            "sellerProductDetail", "saveImg", "orderManage", "orderView",
            "orderDetail", "orderComment", "addReply", "updateRecomment"
    ));

    // 관리자 전용(판매자도 접근 불가) type
    private static final Set<String> ADMIN_ONLY_TYPES = new HashSet<>(Arrays.asList(
            "Adminmanage", "adminhome",
            "membermanage", "ajaxMemberInsert", "ajaxMemberUpdate",
            "checkDuplicate", "deleteMembers", "saveMemo", "loadMemo",
            "deletedmembermanage",
            "ajaxAdminInsert", "checkDuplicateAdmin", "ajaxAdminUpdate",
            "deleteAdmin", "saveadMemo", "loadadMemo",
            "couponmanage", "couponpolicyinsert", "couponpolicydelete",
            "couponpolicyupdate", "couponpolicysearch",
            "noticemanage", "noticeSearch", "noticeWrite", "delNotice",
            "noticedetail", "renotice",
            "faqmanage", "faqWrite", "delfaq", "refaq", "faqdetail",
            "onetomanage", "updateoneto", "reOneTo"
            // 필요시 추가
    ));

    @Override
    public void doFilter(ServletRequest req, ServletResponse res, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest request  = (HttpServletRequest) req;
        HttpServletResponse response = (HttpServletResponse) res;

        String ctx  = request.getContextPath();
        String uri  = request.getRequestURI();
        String type = request.getParameter("type");

        // 관리 및 판매자 영역이 아니면 통과
        if (!isBackofficeType(type)) {
            chain.doFilter(req, res);
            return;
        }

        // 로그인 폼/로그인 처리 등은 통과
        if (type != null && PUBLIC_TYPES.contains(type)) {
            chain.doFilter(req, res);
            return;
        }

        // 인증 체크
        HttpSession session = request.getSession(false);
        Object admin = (session == null) ? null : session.getAttribute("admin");
        String adIdx = (session == null) ? null : String.valueOf(session.getAttribute("ad_idx"));


//        //유효성검사용 없애지 말기 이거 분명 언젠간 다시 사용함
//        HttpSession s = request.getSession(false);
//        System.out.printf("[AdminAuthFilter] REDIRECT to login | type=%s | sid=%s | hasAdmin=%s | adIdx=%s | adRank=%s | uri=%s | qs=%s%n",
//                type,
//                (s != null ? s.getId() : "null"),
//                (s != null && s.getAttribute("admin") != null),
//                (s != null ? s.getAttribute("ad_idx") : null),
//                (s != null ? s.getAttribute("ad_rank") : null),
//                request.getRequestURI(),
//                request.getQueryString()
//        );//여기까지

        if (admin == null || adIdx == null || "null".equals(adIdx)) {
            // 로그인 안된사람 && 세션 만료자 관리자 로그인 페이지
            response.sendRedirect(ctx + "/Controller?type=admin");
            return;
        }

        // 권한 체크: 관리자 전용 type
        String adRank = (session.getAttribute("ad_rank") != null)
                ? String.valueOf(session.getAttribute("ad_rank"))
                : null;

        if (type != null && ADMIN_ONLY_TYPES.contains(type) && !"1".equals(adRank)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        chain.doFilter(req, res);
    }

    private boolean isBackofficeType(String type) {
        if (type == null) return false;
        if (BACKOFFICE_TYPES.contains(type)) return true;
        // 안전장치: "seller"로 시작하는 신규 타입이 생겨도 보호되도록
        return type.startsWith("seller");
    }
}
