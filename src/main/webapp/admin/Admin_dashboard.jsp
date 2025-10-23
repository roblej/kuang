
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>

<style>
  /* 카드 묶음 컨테이너: 왼쪽 사이드와 상단 라인 맞추기 */
  .dashboard-cards{
    margin-top: 33px;                        /* 위에서 33px내림 */
    display: grid;
    /*grid-template-columns: repeat(2, 1fr);   !* 2열 */
    grid-template-columns: 1fr 1fr;
    gap: 20px;                               /* 카드 사이 간격 */
    width: 1000px;
  }

  /* 반응형: 화면 좁아지면 1열 */
  @media (max-width: 900px){
    .dashboard-cards{
      grid-template-columns: 1fr;
    }
  }

  /* 카드 스타일 */
  .dashboard-cards .card{
    background: #fff;
    border-radius: 12px;
    padding: 18px 20px;
    box-shadow: 0 4px 12px rgba(0,0,0,0.06);
    border: 1px solid #eee;
    min-height: 140px;                       /* 높이 통일감 */
  }

  /* 제목/수치 */
  .dashboard-cards .card h3{
    font-size: 16px;
    color: #555;
    margin: 0 0 12px;
    font-weight: 600;
  }

  .dashboard-cards .card p{
    font-size: 24px;                         /* 숫자 강조 */
    font-weight: 700;
    color: #2d2d2d;
    margin: 0;
    line-height: 1.3;
  }

  /* 호버 시 미세 강조 (원하면 제거 가능) */
  .dashboard-cards .card:hover{
    box-shadow: 0 6px 16px rgba(0,0,0,0.08);
    transform: translateY(-1px);
    transition: box-shadow .2s ease, transform .2s ease;
  }
</style>
<!-- 관리자 대시보드 본문 -->
<c:if test="${not empty errorMessage}">
  <div style="color: red; border: 1px solid red; padding: 10px; margin-bottom: 15px;">
    <strong>오류:</strong> ${errorMessage}
  </div>
</c:if>


<section class="dashboard-cards">
<div class="card">
  <h3>전체 회원 수</h3>
  <p>${requestScope.mem_cnt} 명</p>
</div>

<div class="card">
  <h3>신규 가입자 수 (이번 달)</h3>
  <p>${requestScope.rm_cnt}명</p>
</div>

<div class="card">
  <h3>입점 브랜드 수</h3>
  <p>52개</p>
</div>

<div class="card">
  <h3>총 매출(이번 달)</h3>
  <p>${requestScope.totalPrice}원</p>
</div>
</section>
