--------------------------------------------------------------------------------
-- 화승HUB 메뉴 권한 시드 (Tibero)
--
--   선행 : Z_HUB_MENU_HSPF.sql  (메뉴 마스터 + 권한 테이블 생성)
--
--   [이 스크립트가 하는 일]
--     1) AD / HUB_TECH / SU 세 롤의 기존 권한을 지우고 다시 부여한다.
--     2) 모든 메뉴를 열어둔다(READY_YN = 'Y').
--
--   [재실행 안전]
--     대상 롤의 행을 DELETE 후 INSERT 한다. 몇 번 실행해도 결과가 같다.
--     메뉴가 새로 추가되면 이 스크립트만 다시 돌리면 권한이 따라 붙는다.
--     (메뉴 목록을 여기 하드코딩하지 않고 Z_HUB_MENU_HSPF 에서 읽기 때문이다)
--
--   [섹션은 권한을 주지 않는다]
--     홈 / 업무 / 협업 / 관리 는 MENU_TYPE='SECTION' 이다.
--     HubMenuList.jsp 가 "권한 있는 하위 메뉴가 하나라도 있으면 섹션을 보여준다"
--     로 처리하므로 섹션에 권한행을 넣으면 빈 섹션이 노출된다. 넣지 않는다.
--
--   [WRITE_YN / APPR_YN 의 현재 위치]
--     지금은 화면/프로시저가 이 두 컬럼을 읽지 않는다.
--     권한 판정은 프로시저가 V_ROLE_CD 로 직접 한다(USP_HUB_* 참고).
--     여기 값은 "이 롤이 이 메뉴에서 무엇을 할 수 있어야 하는지" 를 기록해 둔 것이고,
--     나중에 화면 버튼 제어를 이 값으로 옮길 때 쓰기 위한 자리다.
--
--   실행 전 HSPLATFORM_TEST 에서 먼저 확인할 것을 권장한다.
--------------------------------------------------------------------------------


--------------------------------------------------------------------------------
-- 1. 현재 상태 확인 (실행 전)
--------------------------------------------------------------------------------
-- SELECT ROLE_CD, COUNT(*) AS MENU_CNT
--   FROM Z_HUB_MENU_AUTH_HSPF
--  WHERE COMP_ID = 'HSN'
--  GROUP BY ROLE_CD
--  ORDER BY ROLE_CD;

-- 부여 대상 롤을 쓰는 사용자가 실제로 있는지 확인한다.
-- SELECT ROLE_CD, COUNT(*) AS USR_CNT
--   FROM Z_USR_INFO_HSPF
--  WHERE COMP_ID = 'HSN'
--    AND ROLE_CD IN ('AD', 'HUB_TECH', 'SU')
--  GROUP BY ROLE_CD
--  ORDER BY ROLE_CD;


--------------------------------------------------------------------------------
-- 2. 대상 롤의 기존 권한 제거
--    여기 없는 롤(기존 TOT 롤들)은 건드리지 않는다.
--------------------------------------------------------------------------------
DELETE FROM Z_HUB_MENU_AUTH_HSPF
 WHERE COMP_ID = 'HSN'
   AND ROLE_CD IN ('AD', 'HUB_TECH', 'SU');


--------------------------------------------------------------------------------
-- 3. 롤별 메뉴 권한 부여
--
--    롤 정의
--      AD        관리자 / 구매팀   - 전체 메뉴, 단 '소싱 요청' 제외, 승인 권한 있음
--      HUB_TECH  기술연구소        - 전체 메뉴, 단 '권한 관리' / '승인 관리' 제외, 승인 권한 없음
--      SU        공급사            - 자기 업무 메뉴만 (아래 DENY 목록 참고)
--
--    DENY 목록에 넣은 이유
--      (HUB_TECH) HUB_APPROVAL  승인은 구매팀 업무다. 기술팀은 소싱 요청까지만 한다.
--      (AD)       HUB_SOURCING  소싱 요청은 기술팀이 올린다. 구매팀은 승인 관리에서 받는다.
--      HUB_PERM       권한 관리는 관리자 전용이다.
--      HUB_SOURCING   소싱센터는 사내가 무엇을 얼마나 찾고 있는지가 그대로 보인다.
--                     USP_HUB_SRC_REQ_HSPF 의 목록 조회는 공급사 단위로 걸러주지
--                     않으므로, 권한을 주면 공급사가 타사 관련 요청까지 전부 본다.
--      HUB_APPROVAL   승인 이력과 반려 의견은 사내 판단 과정이다.
--      HUB_DASHBOARD  사내 집계 지표.
--      HUB_SUPPLIER   공급망 인벤토리는 다른 공급사 정보를 포함한다.
--
--    메뉴를 열거나 막고 싶으면 아래 두 인라인 뷰(R / D)만 고치면 된다.
--------------------------------------------------------------------------------
INSERT INTO Z_HUB_MENU_AUTH_HSPF
    (COMP_ID, ROLE_CD, MENU_ID, READ_YN, WRITE_YN, APPR_YN, USE_YN,
     INSRT_USR_ID, INSRT_DT, UPDT_USR_ID, UPDT_DT)
SELECT M.COMP_ID,
       R.ROLE_CD,
       M.MENU_ID,
       'Y',                    -- READ_YN : 부여 대상은 모두 조회 가능
       R.WRITE_YN,
       R.APPR_YN,
       'Y',
       'SYSTEM', SYSTIMESTAMP, 'SYSTEM', SYSTIMESTAMP
  FROM Z_HUB_MENU_HSPF M,
       ( SELECT 'AD'       AS ROLE_CD, 'Y' AS WRITE_YN, 'Y' AS APPR_YN FROM DUAL
         UNION ALL
         SELECT 'HUB_TECH' AS ROLE_CD, 'Y' AS WRITE_YN, 'N' AS APPR_YN FROM DUAL
         UNION ALL
         SELECT 'SU'       AS ROLE_CD, 'Y' AS WRITE_YN, 'N' AS APPR_YN FROM DUAL ) R
 WHERE M.COMP_ID   = 'HSN'
   AND M.MENU_TYPE = 'PGM'     -- 섹션은 제외 (위 주석 참고)
   AND M.USE_YN    = 'Y'
   AND NOT EXISTS ( SELECT 1
                      FROM ( SELECT 'HUB_TECH' AS ROLE_CD, 'HUB_PERM'      AS MENU_ID FROM DUAL
                             UNION ALL SELECT 'HUB_TECH',  'HUB_APPROVAL'  FROM DUAL
                             UNION ALL SELECT 'AD',        'HUB_SOURCING'  FROM DUAL
                             UNION ALL SELECT 'SU',        'HUB_PERM'      FROM DUAL
                             UNION ALL SELECT 'SU',        'HUB_SOURCING'  FROM DUAL
                             UNION ALL SELECT 'SU',        'HUB_APPROVAL'  FROM DUAL
                             UNION ALL SELECT 'SU',        'HUB_DASHBOARD' FROM DUAL
                             UNION ALL SELECT 'SU',        'HUB_SUPPLIER'  FROM DUAL
                             -- 신규제품 (Z_HUB_MENU_NEWPROD.sql) : 제안은 공급사만, 승인 관리는 사내만
                             UNION ALL SELECT 'AD',        'HUB_NP_PROP'     FROM DUAL
                             UNION ALL SELECT 'HUB_TECH',  'HUB_NP_PROP'     FROM DUAL
                             UNION ALL SELECT 'SU',        'HUB_NP_APPROVAL' FROM DUAL
                             -- 사용자 관리 (Z_HUB_MENU_USER.sql) : 구매팀(가상 롤 HUB_BUYER) 전용
                             UNION ALL SELECT 'AD',        'HUB_USER'        FROM DUAL
                             UNION ALL SELECT 'HUB_TECH',  'HUB_USER'        FROM DUAL
                             UNION ALL SELECT 'SU',        'HUB_USER'        FROM DUAL ) D
                     WHERE D.ROLE_CD = R.ROLE_CD
                       AND D.MENU_ID = M.MENU_ID );

-- 기대 결과 : 25행 (AD 10 / HUB_TECH 9 / SU 6)  <- 메뉴 15개가 전부 열려 있을 때
--
-- [주의] 위 INSERT 는 M.USE_YN = 'Y' 인 메뉴만 대상으로 한다.
--        Z_HUB_MENU_TRIM.sql 을 적용해 메뉴를 3개로 줄인 상태에서 이 스크립트를
--        다시 돌리면 25행이 아니라 5행(AD 2 / HUB_TECH 2 / SU 1)만 들어간다.
--        전체 권한을 되살리려면 Z_HUB_MENU_TRIM.sql 의 7-1 을 먼저 실행한다.


--------------------------------------------------------------------------------
-- 4. 모든 메뉴를 열어둔다 (READY_YN = 'Y')
--
--    READY_YN = 'N' 이면 MainView.js 가 탭을 열지 않고
--    "OOO 화면은 준비중입니다." 토스트만 띄운다.
--
--    [주의] 아래 7개 메뉴는 아직 JSP 가 없다.
--             HUB_WORKPLACE  HUB_DASHBOARD  HUB_SUPPLIER
--             HUB_CHAT       HUB_CALENDAR   HUB_SURVEY    HUB_PERM
--           열어두면 클릭 시 탭 안에서 404 가 난다.
--           "준비중" 토스트가 404 보다 낫다고 판단되면 4-B 를 대신 실행한다.
--------------------------------------------------------------------------------

-- 4-A. 전부 열기 (요청대로 기본 적용)
UPDATE Z_HUB_MENU_HSPF
   SET READY_YN    = 'Y',
       UPDT_USR_ID = 'SYSTEM',
       UPDT_DT     = SYSTIMESTAMP
 WHERE COMP_ID  = 'HSN'
   AND READY_YN <> 'Y';

-- 4-B. 화면이 만들어진 것만 열기 (4-A 대신 쓰는 대안)
-- UPDATE Z_HUB_MENU_HSPF
--    SET READY_YN    = CASE WHEN MENU_TYPE = 'SECTION'
--                             OR MENU_ID IN ('HUB_WORKFLOW', 'HUB_SOURCING',
--                                            'HUB_APPROVAL', 'HUB_PRODUCT')
--                           THEN 'Y' ELSE 'N' END,
--        UPDT_USR_ID = 'SYSTEM',
--        UPDT_DT     = SYSTIMESTAMP
--  WHERE COMP_ID = 'HSN';


--------------------------------------------------------------------------------
-- 5. 커밋
--------------------------------------------------------------------------------
COMMIT;


--------------------------------------------------------------------------------
-- 6. 검증
--------------------------------------------------------------------------------
-- 6-1. 롤별 부여 건수
-- SELECT ROLE_CD, COUNT(*) AS MENU_CNT
--   FROM Z_HUB_MENU_AUTH_HSPF
--  WHERE COMP_ID = 'HSN'
--    AND ROLE_CD IN ('AD', 'HUB_TECH', 'SU')
--  GROUP BY ROLE_CD
--  ORDER BY ROLE_CD;
--   -> AD 10 / HUB_TECH 9 / SU 6

-- 6-2. 롤별로 어떤 메뉴가 보이는지 (섹션 포함, 트리 노출 순서대로)
-- SELECT A.ROLE_CD,
--        S.MENU_NM AS SECTION_NM,
--        M.MENU_NM,
--        M.READY_YN,
--        A.READ_YN, A.WRITE_YN, A.APPR_YN
--   FROM Z_HUB_MENU_AUTH_HSPF A
--        INNER JOIN Z_HUB_MENU_HSPF M
--          ON M.COMP_ID = A.COMP_ID AND M.MENU_ID = A.MENU_ID
--        LEFT OUTER JOIN Z_HUB_MENU_HSPF S
--          ON S.COMP_ID = M.COMP_ID AND S.MENU_ID = M.UP_MENU_ID
--  WHERE A.COMP_ID = 'HSN'
--    AND A.USE_YN  = 'Y'
--  ORDER BY A.ROLE_CD, S.SORT_SEQ, M.SORT_SEQ;

-- 6-3. 샘플 계정 woong3664 (HUB_TECH) 이 볼 메뉴
-- SELECT M.MENU_NM, M.READY_YN, M.MENU_URL
--   FROM Z_USR_INFO_HSPF U
--        INNER JOIN Z_HUB_MENU_AUTH_HSPF A
--          ON A.COMP_ID = U.COMP_ID AND A.ROLE_CD = U.ROLE_CD AND A.READ_YN = 'Y'
--        INNER JOIN Z_HUB_MENU_HSPF M
--          ON M.COMP_ID = A.COMP_ID AND M.MENU_ID = A.MENU_ID AND M.USE_YN = 'Y'
--  WHERE U.COMP_ID = 'HSN'
--    AND U.USR_ID  = 'woong3664'
--  ORDER BY M.SORT_SEQ;

-- 6-4. 권한이 없어 아무에게도 안 보이는 메뉴 확인
-- SELECT M.MENU_ID, M.MENU_NM
--   FROM Z_HUB_MENU_HSPF M
--  WHERE M.COMP_ID   = 'HSN'
--    AND M.MENU_TYPE = 'PGM'
--    AND M.USE_YN    = 'Y'
--    AND NOT EXISTS (SELECT 1 FROM Z_HUB_MENU_AUTH_HSPF A
--                     WHERE A.COMP_ID = M.COMP_ID AND A.MENU_ID = M.MENU_ID
--                       AND A.USE_YN = 'Y' AND A.READ_YN = 'Y');


--------------------------------------------------------------------------------
-- 7. 롤백
--------------------------------------------------------------------------------
-- 7-1. 부여한 권한 되돌리기
-- DELETE FROM Z_HUB_MENU_AUTH_HSPF
--  WHERE COMP_ID = 'HSN'
--    AND ROLE_CD IN ('AD', 'HUB_TECH', 'SU');
-- COMMIT;

-- 7-2. READY_YN 을 최초 시드 상태(만들어진 화면만 열림)로 되돌리기
--      -> 4-B 를 실행하면 된다.
