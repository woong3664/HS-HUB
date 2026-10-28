--------------------------------------------------------------------------------
-- 화승HUB 품목그룹 코드 전환 (Tibero)
--
--   선행 : 01_HUB_SOURCING_DDL.sql   (HUB_CODE_HSPF 생성 + 초기 코드 시드)
--
--   [이 스크립트가 하는 일]
--     화면의 '품목그룹'(구 '카테고리') 콤보박스 값을 ERP 표준 코드로 맞춘다.
--
--       원천 : B_DTL_INFO  MAST_CD = 'BI08'  DTL_CD IN ('TA'..'TH')
--                TA EPDM        TB 천연고무    TC 합성고무    TD 특수고무
--                TE 카본블랙    TF 고무배합유  TG 고무약품    TH 자동차부품
--
--       대상 : HUB_CODE_HSPF  MAST_CD = 'SRC_CAT'
--
--   [왜 B_DTL_INFO 를 직접 조회하지 않고 HUB_CODE_HSPF 로 복사하는가]
--     SRC_CAT 을 읽는 곳이 콤보박스 하나가 아니다.
--       1) USP_HUB_CODE_HSPF           콤보박스 목록
--       2) USP_HUB_SRC_REQ_HSPF        목록/상세의 CAT_NM 조인
--       3) USP_HUB_APPR_HSPF           승인관리 목록의 CAT_NM 조인
--     콤보박스만 B_DTL_INFO 로 돌리면 2)3) 의 조인이 TA~TH 를 못 찾아
--     그리드의 품목그룹 칸이 빈칸이 된다. 세 군데를 모두 고치는 대신
--     코드를 HUB_CODE_HSPF 한 곳으로 모아 프로시저를 건드리지 않는다.
--
--     대신 ERP 에서 BI08 의 이름이 바뀌면 자동으로 따라오지 않는다.
--     이름이 바뀌면 이 스크립트를 다시 실행하면 된다(아래 3번이 이름을 다시 맞춘다).
--
--   [기존 5개 코드(RAW/PART/EQUIP/CHEM/ETC)를 지우지 않는 이유]
--     이미 등록된 소싱요청이 이 값을 들고 있다. 행을 지우면 그 문서들의
--     품목그룹 칸이 빈칸이 된다. USE_YN='N' 으로만 내린다.
--       - 콤보박스 : USP_HUB_CODE_HSPF 가 USE_YN='Y' 만 읽으므로 목록에서 사라진다.
--       - 그리드   : 위 2)3) 의 조인은 USE_YN 을 보지 않으므로 이름은 계속 나온다.
--
--   [재실행 안전]
--     MERGE + UPDATE 라 몇 번 실행해도 결과가 같다.
--
--   실행 후 톰캣 재기동은 필요 없다. 콤보박스는 매번 서버에서 읽는다.
--------------------------------------------------------------------------------


--------------------------------------------------------------------------------
-- 1. 현재 상태 확인 (실행 전)
--------------------------------------------------------------------------------
-- SELECT DTL_CD, DTL_NM, SORT_SEQ, USE_YN
--   FROM HUB_CODE_HSPF
--  WHERE COMP_ID = 'HSN' AND MAST_CD = 'SRC_CAT'
--  ORDER BY SORT_SEQ, DTL_CD;
--   -> 적용 전 : RAW 원자재 / PART 부품 / EQUIP 설비·기계 / CHEM 화학소재 / ETC 기타

-- 원천 코드가 8건 그대로인지 확인한다.
-- SELECT DTL_CD, DTL_NM, PRINT_SEQ
--   FROM B_DTL_INFO
--  WHERE COMP_ID = 'HSN' AND MAST_CD = 'BI08'
--    AND DTL_CD IN ('TA','TB','TC','TD','TE','TF','TG','TH')
--  ORDER BY PRINT_SEQ;

-- 기존 문서가 어떤 코드를 쓰고 있는지 확인한다(아래 4번 판단용).
-- SELECT CAT_CD, COUNT(*) FROM HUB_SRC_REQ_HSPF
--  WHERE COMP_ID = 'HSN' GROUP BY CAT_CD ORDER BY CAT_CD;


--------------------------------------------------------------------------------
-- 2. 기존 코드 내리기
--    지우지 않는다. 위 주석 참고.
--------------------------------------------------------------------------------
UPDATE HUB_CODE_HSPF
   SET USE_YN      = 'N',
       UPDT_USR_ID = 'SYSTEM',
       UPDT_DT     = SYSTIMESTAMP
 WHERE COMP_ID = 'HSN'
   AND MAST_CD = 'SRC_CAT'
   AND DTL_CD IN ('RAW', 'PART', 'EQUIP', 'CHEM', 'ETC')
   AND USE_YN  = 'Y';

-- 기대 결과 : 5행


--------------------------------------------------------------------------------
-- 3. B_DTL_INFO(BI08) 의 TA~TH 를 SRC_CAT 으로 적재
--    이름(DTL_NM)과 정렬(PRINT_SEQ)은 실행 시점의 원천값을 그대로 가져온다.
--    이미 있으면 이름/정렬만 다시 맞추므로 재실행해도 안전하다.
--------------------------------------------------------------------------------
MERGE INTO HUB_CODE_HSPF T
USING ( SELECT 'HSN'              AS COMP_ID,
               'SRC_CAT'          AS MAST_CD,
               D.DTL_CD           AS DTL_CD,
               D.DTL_NM           AS DTL_NM,
               D.PRINT_SEQ * 10   AS SORT_SEQ
          FROM B_DTL_INFO D
         WHERE D.COMP_ID = 'HSN'
           AND D.MAST_CD = 'BI08'
           AND D.DTL_CD IN ('TA','TB','TC','TD','TE','TF','TG','TH') ) S
   ON ( T.COMP_ID = S.COMP_ID AND T.MAST_CD = S.MAST_CD AND T.DTL_CD = S.DTL_CD )
 WHEN MATCHED THEN
      UPDATE SET T.DTL_NM      = S.DTL_NM,
                 T.SORT_SEQ    = S.SORT_SEQ,
                 T.USE_YN      = 'Y',
                 T.UPDT_USR_ID = 'SYSTEM',
                 T.UPDT_DT     = SYSTIMESTAMP
 WHEN NOT MATCHED THEN
      INSERT (COMP_ID, MAST_CD, DTL_CD, DTL_NM, SORT_SEQ, USE_YN,
              INSRT_USR_ID, INSRT_DT, UPDT_USR_ID, UPDT_DT)
      VALUES (S.COMP_ID, S.MAST_CD, S.DTL_CD, S.DTL_NM, S.SORT_SEQ, 'Y',
              'SYSTEM', SYSTIMESTAMP, 'SYSTEM', SYSTIMESTAMP);

-- 기대 결과 : 8행


--------------------------------------------------------------------------------
-- 4. (선택) 기존 문서의 품목그룹 재지정
--
--    구코드와 신코드는 1:1 로 대응되지 않는다.
--      원자재/화학소재 -> 고무약품? 카본블랙? 배합유?  (문서를 봐야 알 수 있다)
--      부품            -> 자동차부품 정도가 가깝다
--      설비/기계       -> 대응되는 신코드가 없다
--    그래서 자동 변환하지 않고 비워 둔다. 구코드 이름은 2번 덕분에 계속 보이므로
--    당장 깨지는 화면은 없다.
--
--    현재 대상은 아래 4건이며 전부 테스트 문서다(제목이 '테스트...').
--      SR26080001 CHEM  / SR26080002 EQUIP / SR26080003 PART / SR26100001 PART
--
--    실제 업무 문서가 아니라고 확인되면 아래 중 하나를 골라 실행한다.
--
-- 4-A. 테스트 문서의 품목그룹을 비운다
-- UPDATE HUB_SRC_REQ_HSPF
--    SET CAT_CD = NULL, UPDT_USR_ID = 'SYSTEM', UPDT_DT = SYSTIMESTAMP
--  WHERE COMP_ID = 'HSN'
--    AND CAT_CD IN ('RAW', 'PART', 'EQUIP', 'CHEM', 'ETC');
-- COMMIT;
--
-- 4-B. 신코드로 옮긴다 (매핑은 업무 확인 후 직접 채울 것)
-- UPDATE HUB_SRC_REQ_HSPF
--    SET CAT_CD = CASE CAT_CD
--                      WHEN 'PART'  THEN 'TH'   -- 부품 -> 자동차부품
--                      WHEN 'CHEM'  THEN 'TG'   -- 화학소재 -> 고무약품
--                      WHEN 'EQUIP' THEN NULL   -- 대응 코드 없음
--                      ELSE CAT_CD END,
--        UPDT_USR_ID = 'SYSTEM', UPDT_DT = SYSTIMESTAMP
--  WHERE COMP_ID = 'HSN'
--    AND CAT_CD IN ('RAW', 'PART', 'EQUIP', 'CHEM', 'ETC');
-- COMMIT;


--------------------------------------------------------------------------------
-- 5. 커밋
--------------------------------------------------------------------------------
COMMIT;


--------------------------------------------------------------------------------
-- 6. 검증
--------------------------------------------------------------------------------
-- 6-1. 콤보박스에 실제로 뜨는 목록 (USP_HUB_CODE_HSPF 와 같은 조건)
-- SELECT DTL_CD, DTL_NM, SORT_SEQ
--   FROM HUB_CODE_HSPF
--  WHERE COMP_ID = 'HSN' AND MAST_CD = 'SRC_CAT' AND USE_YN = 'Y'
--  ORDER BY SORT_SEQ, DTL_CD;
--   -> 8행 : EPDM / 천연고무 / 합성고무 / 특수고무 / 카본블랙 / 고무배합유 / 고무약품 / 자동차부품

-- 6-2. 원천과 이름이 어긋난 코드가 있는지
-- SELECT H.DTL_CD, H.DTL_NM AS HUB_NM, D.DTL_NM AS ERP_NM
--   FROM HUB_CODE_HSPF H
--        INNER JOIN B_DTL_INFO D
--          ON D.COMP_ID = H.COMP_ID AND D.MAST_CD = 'BI08' AND D.DTL_CD = H.DTL_CD
--  WHERE H.COMP_ID = 'HSN' AND H.MAST_CD = 'SRC_CAT'
--    AND H.DTL_NM <> D.DTL_NM;
--   -> 0행이어야 한다. 나오면 이 스크립트를 다시 실행한다.

-- 6-3. 이름이 안 나오는 문서가 있는지 (그리드 빈칸 확인)
-- SELECT A.SRC_NO, A.CAT_CD
--   FROM HUB_SRC_REQ_HSPF A
--        LEFT OUTER JOIN HUB_CODE_HSPF C
--          ON C.COMP_ID = A.COMP_ID AND C.MAST_CD = 'SRC_CAT' AND C.DTL_CD = A.CAT_CD
--  WHERE A.COMP_ID = 'HSN'
--    AND A.CAT_CD IS NOT NULL
--    AND C.DTL_CD IS NULL;
--   -> 0행이어야 한다.


--------------------------------------------------------------------------------
-- 7. 롤백
--------------------------------------------------------------------------------
-- 7-1. 신코드 내리고 구코드 복구
-- UPDATE HUB_CODE_HSPF
--    SET USE_YN = 'N', UPDT_USR_ID = 'SYSTEM', UPDT_DT = SYSTIMESTAMP
--  WHERE COMP_ID = 'HSN' AND MAST_CD = 'SRC_CAT'
--    AND DTL_CD IN ('TA','TB','TC','TD','TE','TF','TG','TH');
-- UPDATE HUB_CODE_HSPF
--    SET USE_YN = 'Y', UPDT_USR_ID = 'SYSTEM', UPDT_DT = SYSTIMESTAMP
--  WHERE COMP_ID = 'HSN' AND MAST_CD = 'SRC_CAT'
--    AND DTL_CD IN ('RAW','PART','EQUIP','CHEM','ETC');
-- COMMIT;

-- 7-2. 신코드를 완전히 제거 (4번을 실행해 신코드를 쓰는 문서가 생겼다면 하지 말 것)
-- DELETE FROM HUB_CODE_HSPF
--  WHERE COMP_ID = 'HSN' AND MAST_CD = 'SRC_CAT'
--    AND DTL_CD IN ('TA','TB','TC','TD','TE','TF','TG','TH');
-- COMMIT;
