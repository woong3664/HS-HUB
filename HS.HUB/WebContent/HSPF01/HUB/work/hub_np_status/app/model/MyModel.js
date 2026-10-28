/*
 * 신규 제품 제안 현황 모델 (hub_np_prop 과 같은 커서 컬럼)
 *   서버는 모든 값을 문자열로 내려준다(hubRsToJson). 숫자만 형변환한다.
 */
Ext.define('HUB_NP_STATUS.model.MyModel', {
    extend: 'Ext.data.Model',

    idProperty: 'NP_NO',

    fields: [
        { name: 'NP_NO',        type: 'string' },
        { name: 'BP_CD',        type: 'string' },
        { name: 'BP_NM',        type: 'string' },
        { name: 'PROD_NM',      type: 'string' },
        { name: 'CAT_CD',       type: 'string' },
        { name: 'CAT_NM',       type: 'string' },
        { name: 'MAKER',        type: 'string' },
        { name: 'ORIGIN',       type: 'string' },
        { name: 'MODEL_NO',     type: 'string' },
        { name: 'UNIT_PRC',     type: 'number', allowNull: true },
        { name: 'CURR_CD',      type: 'string' },
        { name: 'MOQ',          type: 'number', allowNull: true },
        { name: 'UOM',          type: 'string' },
        { name: 'LEAD_TIME',    type: 'int',    allowNull: true },
        { name: 'PROD_DESC',    type: 'string' },
        { name: 'APPLY_DESC',   type: 'string' },
        { name: 'REMARK',       type: 'string' },
        { name: 'STAT_CD',      type: 'string' },
        { name: 'STAT_NM',      type: 'string' },
        { name: 'STAT_CLS',     type: 'string' },
        { name: 'REQ_USR_ID',   type: 'string' },
        { name: 'REQ_USR_NM',   type: 'string' },
        { name: 'SUB_DT',       type: 'string' },
        { name: 'RCV_USR_NM',   type: 'string' },
        { name: 'RCV_DT',       type: 'string' },
        { name: 'RCV_COMMENT',  type: 'string' },
        { name: 'RCV_RESULT',   type: 'string' },
        { name: 'TECH_USR_NM',  type: 'string' },
        { name: 'TECH_DT',      type: 'string' },
        { name: 'TECH_COMMENT', type: 'string' },
        { name: 'TECH_RESULT',  type: 'string' },
        { name: 'INSRT_DT',     type: 'string' },
        { name: 'EDITABLE_YN',  type: 'string' },
        /* 첨부 보유 여부. 목록의 '첨부서류' 칸 표시용 */
        { name: 'FILE_CNT',     type: 'int' },
        { name: 'MSDS_YN',      type: 'string' },
        { name: 'TDS_YN',       type: 'string' },
        { name: 'COA_YN',       type: 'string' },
        /* 낙관적 락 토큰. 수정/액션 시 그대로 되돌려 보낸다. */
        { name: 'VER_TOKEN',    type: 'string' }
    ]
});
