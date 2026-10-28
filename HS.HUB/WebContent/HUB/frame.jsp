<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
	/* ── 세션 관리 ── 출력 전에 검사해야 sendRedirect가 안전하게 동작한다. */
	String userId = (String) session.getAttribute("user_id");
	String compId = (String) session.getAttribute("comp_id");
	String ctx    = request.getContextPath();

	if (userId == null || userId.trim().isEmpty() || compId == null || compId.trim().isEmpty()) {
		response.sendRedirect(ctx + "/HSPF01/common/login/login.jsp");
		return;
	}
%>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<meta http-equiv="X-UA-Compatible" content="IE=Edge,chrome=1">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>화승 HUB — 통합 소싱 플랫폼</title>
<link rel="stylesheet" type="text/css" href="<%=ctx%>/HUB/css/hub.css">
</head>
<body>

<header>
  <div class="logo">HWASEUNG</div>
  <div class="htitle">화승 HUB</div>
  <div class="huser">
    <button class="btn ghost sm" style="font-size:12px;padding:5px 12px"
            onclick="HUB.toast('고급 검색 — 준비 중')">&#128269; 고급 검색</button>
    <div class="bell-wrap" onclick="HUB.toggleNotif(event)">
      <span class="bell-ico">&#128276;</span>
      <span class="bell-badge" id="bellBadge">0</span>
      <div class="notif-panel" id="notifPanel">
        <div class="notif-head">
          <span class="nh-title">알림</span>
          <span class="nh-all">모두 읽음</span>
        </div>
        <div class="notif-list" id="notifList">
          <div class="notif-empty">새 알림이 없습니다.</div>
        </div>
      </div>
    </div>
    <span class="ico"></span>
    <span id="userLabel"><%=userId%></span>
    <span class="logout" onclick="HUB.logout()">&#9099; 로그아웃</span>
  </div>
</header>

<div class="shell">
  <aside>
    <div class="smode">
      <div class="lbl">SYSTEM MODE</div>
      <div class="val"><span class="shield">&#128737;</span><span id="modeLabel">Admin Portal</span></div>
    </div>

    <nav id="nav">
      <div class="nav-sec">홈</div>
      <div class="nav-item" data-page="home"   data-title="마이워크플레이스"><span class="ni">&#127968;</span> 마이워크플레이스</div>

      <div class="nav-sec">업무</div>
      <div class="nav-item" data-page="dash"   data-title="통합 대시보드"><span class="ni">&#9638;</span> 통합 대시보드</div>
      <div class="nav-item" data-page="flow"   data-title="HUB 워크플로우"><span class="ni">&#8997;</span> HUB 워크플로우</div>
      <div class="nav-item" data-page="prod"   data-title="제품 소개 및 제안"><span class="ni">&#9636;</span> 제품 소개 및 제안</div>
      <div class="nav-item" data-page="src"    data-title="소싱 센터"><span class="ni">&#9678;</span> 소싱 센터</div>
      <div class="nav-item" data-page="sup"    data-title="공급망 인벤토리"><span class="ni">&#127970;</span> 공급망 인벤토리</div>
      <div class="nav-item" data-page="appr"   data-title="승인 관리"><span class="ni">&#128229;</span> 승인 관리<span class="nav-badge" id="apprBadge">0</span></div>

      <div class="nav-sec">협업</div>
      <div class="nav-item" data-page="chat"   data-title="실시간 채팅"><span class="ni">&#128172;</span> 실시간 채팅</div>
      <div class="nav-item" data-page="cal"    data-title="일정 관리"><span class="ni">&#128197;</span> 일정 관리</div>
      <div class="nav-item" data-page="survey" data-title="서베이"><span class="ni">&#128203;</span> 서베이</div>

      <div class="nav-sec">관리</div>
      <div class="nav-item" data-page="perm"   data-title="권한 관리"><span class="ni">&#128737;</span> 권한 관리</div>
    </nav>

    <div class="simbox">
      <div class="lbl">권한 시뮬레이션</div>
      <select id="roleSel">
        <option value="admin">관리자 / 구매팀</option>
        <option value="technical">기술연구소</option>
        <option value="supplier">공급사</option>
      </select>
    </div>
    <div class="copyr">&copy; 2026 HWASEUNG CORPORATION</div>
  </aside>

  <div class="main-wrap">
    <!-- 탭바 : HUB.renderTabBar()가 그린다 -->
    <div class="tab-bar" id="tabBar"></div>

    <!-- 콘텐츠 : 탭마다 .pane 하나, 화면은 iframe으로 로드 -->
    <main id="main">
      <div class="pane active" id="paneHome">
        <div class="home-hero">
          <div class="hh-logo">화승 HUB</div>
          <div class="hh-sub">통합 소싱 플랫폼</div>
          <div class="hh-hint">왼쪽 메뉴에서 업무를 선택하세요.</div>
        </div>
      </div>
    </main>
  </div>
</div>

<footer>
  <div>&copy; 2026 HWASEUNG CORPORATION</div>
  <div><%=compId%> &middot; <%=userId%></div>
</footer>

<div class="ov" id="ov"></div>
<div class="toast" id="toast"></div>

<script type="text/javascript">
  var HUB_CTX = '<%=ctx%>';
</script>
<script type="text/javascript" src="<%=ctx%>/HUB/js/hub.js"></script>
</body>
</html>
