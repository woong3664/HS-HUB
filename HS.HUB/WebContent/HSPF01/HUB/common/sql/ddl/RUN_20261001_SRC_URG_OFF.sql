--------------------------------------------------------------------------------
-- 실행 시트 : 긴급도 폐지 + 소싱센터 목록 컬럼 정리  (2026-10-01)
--
--   운영(HSPLATFORM)에 그대로 붙여넣어 실행하는 스크립트다.
--
--   [무엇이 바뀌나]
--     1) 긴급도(SRC_URG) 를 전 메뉴에서 뺀다.
--        소싱센터 / 승인관리 / 제품소개및제안 세 화면 모두에서 사라진다.
--     2) 소싱센터 목록에 '요청부서'(REQ_DEPT_NM) 를 새로 내려준다.
--        화면 컬럼 순서를 접수일·요청번호·요청부서·요청자·품목그룹·품목명·
--        제목·업무진행현황·관련 공급사 요청 현황 으로 맞추기 위해 필요하다.
--     3) 소싱센터 검색조건의 '내 요청만' 을 없애고 그리드 컬럼 필터로 대체한다.
--        프로시저의 V_MINE_YN 조건절을 걷어낸다.
--
--   [테이블은 건드리지 않는다]
--     HUB_SRC_REQ_HSPF.URG_CD 컬럼은 그대로 둔다.
--       · NOT NULL DEFAULT 'NORMAL' 이라 INSERT 에서 빼도 문제없다.
--       · 기존 문서 4건이 값을 들고 있고, 지워서 얻는 것이 없다.
--     프로시저 파라미터 V_URG_CD / V_MINE_YN 도 자리를 유지한다.
--       뺐다면 JSP(prepareCall 의 ? 개수)와 동시에 배포해야 한다.
--       자리를 두면 SQL 과 JSP 배포 순서가 어긋나도 화면이 죽지 않는다.
--
--   [실행 순서] 1 -> 2 -> COMMIT -> 3(검증)
--   [배포]      SQL 실행과 WebContent 배포는 순서 상관없다(위 사유).
--   [소요]      즉시. 톰캣 재기동 불필요.
--------------------------------------------------------------------------------


--------------------------------------------------------------------------------
-- 1. 프로시저 재생성
--
--    02_HUB_SOURCING_PROC.sql 을 통째로 실행한다.
--    전부 CREATE OR REPLACE 라 몇 번 실행해도 안전하다.
--
--    이번에 바뀐 것
--      USP_HUB_SRC_REQ_HSPF   S     : URG 3개 컬럼 / SRC_URG 조인 / 긴급도 조건 제거
--                                     REQ_DEPT_NM (B_DEPT_HSPF 조인) 추가
--                                     V_MINE_YN 조건절 제거
--                             S_ONE : URG_CD 제거
--                             I / U : URG_CD 세팅 제거 (DEFAULT 'NORMAL' 사용)
--      USP_HUB_APPR_HSPF      S     : URG 3개 컬럼 / SRC_URG 조인 / 긴급도 조건 제거
--                                     ORDER BY 의 긴급도 정렬키 제거
--      USP_HUB_PROD_PROP_HSPF S_SRC : URG_CD / URG_NM / SRC_URG 조인 제거
--------------------------------------------------------------------------------
-- @02_HUB_SOURCING_PROC.sql  (파일 내용을 그대로 실행)


--------------------------------------------------------------------------------
-- 2. 긴급도 코드 내리기 (행은 남긴다)
--    기존 소싱요청이 URG_CD 값을 들고 있다. USE_YN='N' 이면 콤보박스에서만
--    사라지고, 혹시 남은 조인이 있어도 이름 표시는 계속 된다.
--------------------------------------------------------------------------------
UPDATE HUB_CODE_HSPF
   SET USE_YN      = 'N',
       UPDT_USR_ID = 'SYSTEM',
       UPDT_DT     = SYSTIMESTAMP
 WHERE COMP_ID = 'HSN'
   AND MAST_CD = 'SRC_URG'
   AND USE_YN  = 'Y';

-- 기대 : 3행 (URGENT / PRIOR / NORMAL)


-- 컬럼 코멘트 갱신 (01_HUB_SOURCING_DDL.sql 114줄과 같은 문장)
-- DDL 이라 Tibero 에서 자동 커밋된다. 데이터에는 영향이 없다.
COMMENT ON COLUMN HUB_SRC_REQ_HSPF.URG_CD IS '[폐지] 긴급도. 화면/프로시저에서 쓰지 않는다. 신규 행은 DEFAULT NORMAL';


COMMIT;


--------------------------------------------------------------------------------
-- 3. 검증 (실행 후)
--------------------------------------------------------------------------------
-- 3-1. 긴급도 코드가 모두 내려갔는지. 0행이어야 한다.
SELECT DTL_CD, DTL_NM, USE_YN
  FROM HUB_CODE_HSPF
 WHERE COMP_ID = 'HSN' AND MAST_CD = 'SRC_URG' AND USE_YN = 'Y';

-- 3-2. 프로시저가 정상 컴파일됐는지. 0행이어야 한다.
SELECT OBJECT_NAME, OBJECT_TYPE, STATUS
  FROM USER_OBJECTS
 WHERE OBJECT_NAME IN ('USP_HUB_SRC_REQ_HSPF', 'USP_HUB_APPR_HSPF',
                       'USP_HUB_PROD_PROP_HSPF', 'USP_HUB_PROD_PROP_FILE_HSPF',
                       'USP_HUB_CODE_HSPF', 'USP_HUB_HIST_INS_HSPF',
                       'UFN_HUB_DOC_NO_HSPF')
   AND STATUS <> 'VALID';

-- 3-3. 소싱센터 목록에 요청부서가 실제로 내려오는지.
--      REQ_DEPT_CD 가 있는 문서인데 REQ_DEPT_NM 이 비면 B_DEPT_HSPF 에
--      해당 부서코드가 없는 것이다(데이터 문제. 화면은 빈칸으로 둔다).
SELECT A.SRC_NO, A.REQ_DEPT_CD, B1.DEPT_NM
  FROM HUB_SRC_REQ_HSPF A
       LEFT OUTER JOIN B_DEPT_HSPF B1
         ON B1.COMP_ID = A.COMP_ID AND B1.DEPT_CD = A.REQ_DEPT_CD
 WHERE A.COMP_ID = 'HSN'
   AND A.USE_YN  = 'Y'
   AND A.REQ_DEPT_CD IS NOT NULL
   AND B1.DEPT_NM IS NULL;


--------------------------------------------------------------------------------
-- 4. 롤백
--    화면(WebContent)을 되돌리지 않으면 2번만 돌려놔도 의미가 없다.
--    프로시저는 이 변경 이전의 02_HUB_SOURCING_PROC.sql 을 다시 실행한다.
--------------------------------------------------------------------------------
-- UPDATE HUB_CODE_HSPF
--    SET USE_YN = 'Y', UPDT_USR_ID = 'SYSTEM', UPDT_DT = SYSTIMESTAMP
--  WHERE COMP_ID = 'HSN' AND MAST_CD = 'SRC_URG';
-- COMMIT;
