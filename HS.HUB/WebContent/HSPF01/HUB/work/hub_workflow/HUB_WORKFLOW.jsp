<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>HUB 워크플로우</title>
<%--
	화승HUB 워크플로우 조회 화면
	  메뉴 : Z_HUB_MENU_HSPF.MENU_ID = 'HUB_WORKFLOW'
	  참고 : /HSPF01/화승HUB_R3.html 의 renderFlow() / renderStepDetail()

	6단계 프로세스 정의는 현재 화면 내 상수(WORKFLOW)로 보유한다.
	단계 정의를 업무에서 직접 관리하게 되면 별도 테이블로 분리한다.
--%>
<style>
:root{
  --font:'현대하모니L','HyundaiHarmonyL','Apple SD Gothic Neo','Malgun Gothic','맑은 고딕',sans-serif;
  --navy:#16243d;--blue:#1a4f8b;--blue-d:#143d6b;--hblue:#0b5cab;
  --line:#e3e8ef;--bg:#eef1f5;--card:#fff;--txt:#2a3344;--muted:#74819a;
}
*{box-sizing:border-box;margin:0;padding:0}
html,body{font-family:var(--font);height:100%}
body{background:var(--bg);color:var(--txt);font-size:14px;line-height:1.5;-webkit-font-smoothing:antialiased}
.wrap{padding:22px 26px}

.page-title{font-size:19px;font-weight:700;color:var(--blue-d);margin-bottom:18px;display:flex;align-items:center;gap:10px;flex-wrap:wrap}

/* 범례 */
.wf-legend{display:flex;gap:16px;margin-bottom:16px;flex-wrap:wrap}
.wf-leg{display:flex;align-items:center;gap:6px;font-size:12.5px;color:#5b6880}
.wf-dot{width:12px;height:12px;border-radius:3px;flex-shrink:0}

/* 단계 카드 */
.wf-track{display:flex;gap:6px;overflow-x:auto;padding-bottom:12px;margin-bottom:4px}
.wf-step{min-width:190px;flex:1;background:var(--card);border:1px solid var(--line);border-radius:8px;overflow:hidden;cursor:pointer;transition:.15s}
.wf-step:hover{box-shadow:0 4px 14px rgba(20,60,110,.12);transform:translateY(-2px)}
.wf-step.active{border-color:var(--hblue);box-shadow:0 4px 14px rgba(20,60,110,.18)}
.wf-step .sh{padding:11px 14px;color:#fff;font-weight:700;font-size:13px;display:flex;justify-content:space-between;align-items:center;gap:8px}
.wf-step .ph{font-size:10px;opacity:.85;font-weight:500;white-space:nowrap}
.wf-step .sb{padding:11px 14px}
.wf-step .sb .ttl{font-weight:600;font-size:12.5px;color:#26303f;margin-bottom:6px}
.wf-step .sb .li{font-size:11.5px;color:#5b6880;line-height:1.7;white-space:pre-line}
.wf-arrow{display:flex;align-items:center;color:#9fb0c9;font-size:14px;flex-shrink:0}
.stage1 .sh{background:#1f6fb2}.stage2 .sh{background:#2585c4}
.stage3 .sh{background:#1f9d57}.stage4 .sh{background:#27a866}
.stage5 .sh{background:#e8722d}.stage6 .sh{background:#d33a3a}

/* 단계 상세 */
.wf-detail{background:var(--card);border:1px solid var(--line);border-radius:8px;overflow:hidden;margin-top:14px}
.wf-dh{background:var(--navy);color:#fff;padding:13px 20px;font-weight:700;font-size:14px;display:flex;align-items:center;gap:10px;flex-wrap:wrap}
.wf-dh .pill{background:#2a3a57;font-size:11px;padding:3px 9px;border-radius:20px;font-weight:400}
.wf-roles{display:grid;grid-template-columns:repeat(3,1fr);border-bottom:1px solid #eef1f5;background:#f9fbfe}
.wf-role{padding:12px 18px;border-right:1px solid #eef1f5}
.wf-role:last-child{border-right:none}
.wf-role .rl{font-size:12px;font-weight:700;color:var(--navy);margin-bottom:5px}
.wf-role .rv{font-size:12px;color:#5b6880;line-height:1.7;white-space:pre-line}
.wf-grid{display:grid;grid-template-columns:repeat(4,1fr)}
.wf-cell{padding:13px 18px;border-right:1px solid #eef1f5;border-bottom:1px solid #eef1f5}
.wf-cell .cl{font-size:11px;color:var(--hblue);font-weight:700;letter-spacing:.4px;margin-bottom:6px;text-transform:uppercase}
.wf-cell .cv{font-size:12px;color:#3a4759;line-height:1.7;white-space:pre-line}

@media(max-width:1100px){ .wf-grid{grid-template-columns:repeat(2,1fr)} }
@media(max-width:760px){ .wf-roles{grid-template-columns:1fr} .wf-grid{grid-template-columns:1fr} }
</style>
</head>
<body>

<div class="wrap">
  <div class="page-title">HUB 워크플로우 — 6단계 프로세스</div>
  <div class="wf-legend">
    <div class="wf-leg"><span class="wf-dot" style="background:#1f6fb2"></span>1단계 · 개발기획/소싱</div>
    <div class="wf-leg"><span class="wf-dot" style="background:#1f9d57"></span>2단계 · 전략수립/제안</div>
    <div class="wf-leg"><span class="wf-dot" style="background:#d33a3a"></span>3단계 · 선정/사후관리</div>
  </div>
  <div class="wf-track" id="wfTrack"></div>
  <div id="wfDetail"></div>
</div>

<script>
/* ── 6단계 프로세스 정의 (화승HUB_R3.html workflow 배열) ── */
var WORKFLOW = [
  {stage:1,ph:"1단계",no:"1.",title:"개발기획/탐색",sub:"개발기획 및 시장동향 탐색",
   bullets:"· 개발 과제 도출\n· 시장/기술 동향 조사\n· 실시간 니즈 식별",
   nw:"·HUB 운영/정책 수립\n·VOC 분류기준 관리",hs:"·BU 개발과제 등록\n·시장/기술 동향 공유",sp:"·신기술/소재 정보 제공\n·니즈 응답",
   lead:"화승코퍼레이션\n(BU 개발과제)",support:"네트웍스(HUB운영)\n공급사(정보제공)",
   input:"·BU 개발로드맵\n·시장/고객 요구사항\n·VOC 신규소재 요청",output:"·개발과제서\n·탐색 키워드/사양\n·공개게시판 등록글",
   func:"·과제 등록/분류\n·카테고리별 알림 발송\n·필터/검색 기능",state:"탐색중 / 접수",
   exc:"과제 보류 → 재검토\n중복과제 → 통합",trig:"과제서 승인"},
  {stage:2,ph:"1단계",no:"2.",title:"정보등록/소싱",sub:"관련 업체정보 등록 및 소싱추진",
   bullets:"· 공급사 정보 등록\n· 신규 소싱 대상 발굴\n· 품목매칭",
   nw:"·공급사 DB 관리\n·매칭 알고리즘 운영",hs:"·소싱 품목 등록\n·공급사 후보 추천",sp:"·공급사 정보 등록\n·소싱 제안 접수",
   lead:"네트웍스\n(매칭/공급사 DB)",support:"화승코퍼레이션(소싱)\n공급사(등록/제안)",
   input:"·개발과제 리스트\n·공급사 DB\n·니즈/VOC 양식",output:"·공급사 등록정보\n·제안 접수 리스트\n·공개게시판 매칭 결과",
   func:"·자동 매칭(키워드/카테고리)\n·공급사 초대 알림\n·공개게시판 1:1 문의",state:"소싱중 / 제안접수",
   exc:"소싱 실패 → 재소싱/등록\n공급사 미응답 → 재알림",trig:"소싱 대상 선정"},
  {stage:3,ph:"2단계",no:"3.",title:"전략수립",sub:"정보분석 및 전략수립",
   bullets:"· 수집정보 분석\n· 원가/품질 전략 설정\n· 대안 원자재 검토",
   nw:"·정보 분석 툴 제공\n·전략 템플릿 표준화",hs:"·구매전략 수립\n·Target Cost 산정",sp:"·원가/품질 데이터 제공\n·대안 소재 제시",
   lead:"화승코퍼레이션\n(구매전략)",support:"네트웍스(분석)\n공급사(데이터)",
   input:"·소싱 품목 정보\n·공급사 제안 데이터\n·과거 유사사례 DB",output:"·구매전략서\n·Target Cost / 타겟 스펙\n·대안 소재 리스트",
   func:"·데이터 집계/시각화\n·전략 템플릿 제공\n·유사사례 검색 DB",state:"수립중 / 수립완료",
   exc:"전략 재검토 → 단계 회귀\n데이터 부족 → VOC 추가수집",trig:"전략서 확정"},
  {stage:4,ph:"2단계",no:"4.",title:"전략제안서",sub:"원자재 전략제안서 접수",
   bullets:"· 공급사 제안서 제출\n· 제안 내용 검토\n· 재제출/보완 요청",
   nw:"·제안서 접수 폼 운영\n·검증 체크리스트 관리",hs:"·제안서 평가/검토\n·보완요청 발의",sp:"·전략제안서 제출\n·보완사항 재제출",
   lead:"공급사\n(제안서 제출)",support:"화승코퍼레이션(평가)\n네트웍스(접수폼)",
   input:"·구매전략서\n·공급사 제안서 양식\n·VOC 처리 기한",output:"·공급사 제안서\n·평가 점수표\n·보완요청 내역",
   func:"·제안서 접수 폼\n·체크리스트 자동검증\n·타임라인 카운트다운",state:"검토중 / 보완요청 / 보류",
   exc:"보완요청/반려 → 공급사 재제출\n기한초과 → 자동 리마인드",trig:"제안서 검토 승인"},
  {stage:5,ph:"3단계",no:"5.",title:"업체선정",sub:"업체선정 및 단가확정",
   bullets:"· 최종 공급사 선정\n· 단가/조건 협상",
   nw:"·평가 결과 집계\n·계약정보 HUB 등재",hs:"·최종 공급사 선정\n·계약/단가 협상",sp:"·최종 조건 합의\n·계약 체결",
   lead:"화승코퍼레이션\n(선정)",support:"네트웍스(아카이빙)\n공급사(조건합의)",
   input:"·제안서 평가서\n·타당성 검토서\n·단가/조건 협상내역",output:"·계약서/단가표\n·HUB 등재 데이터\n·공지사항(선정결과)",
   func:"·평가점수 자동집계\n·계약정보 HUB 등재\n·공지사항 모듈 게시",state:"선정완료 / 계약체결",
   exc:"선정 보류/재선정 → 4단계 회귀\n계약 이원 → VOC 접수",trig:"계약서 서명"},
  {stage:6,ph:"3단계",no:"6.",title:"결과도출/사후관리",sub:"공급사 평가 및 원가절감 성과",
   bullets:"· 공급사 KPI 평가\n· 원가절감 성과측정\n· DB 아카이브",
   nw:"·KPI 자동 산정\n·지식 DB 아카이브",hs:"·공급사 KPI 평가\n·원가절감 검증",sp:"·납기/품질 실적 제공\n·VOC 대응",
   lead:"네트웍스\n(아카이브)",support:"화승코퍼레이션(평가)",
   input:"·계약 실적 데이터\n·품질/납기 실적\n·VOC/이슈 내역",output:"·공급사 KPI 리포트\n·지식 DB 아카이브\n·만족도 지표",
   func:"·원가절감 자동산정\n·유사사례 검색 DB\n·만족도 팝업 조사",state:"사후관리중 / 평가완료",
   exc:"이슈 발생 → VOC 트랙 연계\n품질불량 → 보완요청",trig:"성과 리포트 확정"}
];

var activeStep = 0;

function esc(s){
  return String(s == null ? '' : s)
    .replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;')
    .replace(/"/g,'&quot;').replace(/'/g,'&#39;');
}

function renderTrack(){
  var h = '';
  for(var i = 0; i < WORKFLOW.length; i++){
    var w = WORKFLOW[i];
    h += '<div class="wf-step stage' + w.stage + (i === activeStep ? ' active' : '') + '" data-step="' + i + '">'
       +   '<div class="sh"><span>' + esc(w.no) + ' ' + esc(w.title) + '</span><span class="ph">' + esc(w.ph) + '</span></div>'
       +   '<div class="sb"><div class="ttl">' + esc(w.sub) + '</div><div class="li">' + esc(w.bullets) + '</div></div>'
       + '</div>';
    if(i < WORKFLOW.length - 1){
      h += '<div class="wf-arrow">&#9654;</div>';
    }
  }
  document.getElementById('wfTrack').innerHTML = h;
}

function renderDetail(){
  var w = WORKFLOW[activeStep];
  document.getElementById('wfDetail').innerHTML =
      '<div class="wf-detail">'
    +   '<div class="wf-dh">&#128205; ' + esc(w.no) + ' ' + esc(w.title)
    +     ' <span class="pill">' + esc(w.ph) + '</span>'
    +     ' <span class="pill">상태: ' + esc(w.state) + '</span></div>'
    +   '<div class="wf-roles">'
    +     '<div class="wf-role"><div class="rl">&#128309; 네트웍스</div><div class="rv">' + esc(w.nw) + '</div></div>'
    +     '<div class="wf-role"><div class="rl">&#128994; 화승코퍼레이션</div><div class="rv">' + esc(w.hs) + '</div></div>'
    +     '<div class="wf-role"><div class="rl">&#128992; 공급사</div><div class="rv">' + esc(w.sp) + '</div></div>'
    +   '</div>'
    +   '<div class="wf-grid">'
    +     '<div class="wf-cell"><div class="cl">주관</div><div class="cv">' + esc(w.lead) + '</div></div>'
    +     '<div class="wf-cell"><div class="cl">서포트</div><div class="cv">' + esc(w.support) + '</div></div>'
    +     '<div class="wf-cell"><div class="cl">Input</div><div class="cv">' + esc(w.input) + '</div></div>'
    +     '<div class="wf-cell"><div class="cl">Output</div><div class="cv">' + esc(w.output) + '</div></div>'
    +     '<div class="wf-cell"><div class="cl">시스템 Function</div><div class="cv">' + esc(w.func) + '</div></div>'
    +     '<div class="wf-cell"><div class="cl">예외처리</div><div class="cv">' + esc(w.exc) + '</div></div>'
    +     '<div class="wf-cell"><div class="cl">완료 트리거</div><div class="cv">&#9989; ' + esc(w.trig) + '</div></div>'
    +     '<div class="wf-cell"><div class="cl">상태값</div><div class="cv">' + esc(w.state) + '</div></div>'
    +   '</div>'
    + '</div>';
}

function setStep(i){
  activeStep = i;
  renderTrack();
  renderDetail();
}

document.getElementById('wfTrack').addEventListener('click', function(e){
  var card = e.target.closest ? e.target.closest('.wf-step') : null;
  if(card && card.getAttribute('data-step') !== null){
    setStep(parseInt(card.getAttribute('data-step'), 10));
  }
});

renderTrack();
renderDetail();
</script>

</body>
</html>
