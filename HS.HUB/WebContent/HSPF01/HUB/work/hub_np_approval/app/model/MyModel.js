/*
 * 신규제품 승인 관리 목록 모델
 */
Ext.define('HUB_NP_APPROVAL.model.MyModel', {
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
        { name: 'REQ_USR_NM',   type: 'string' },
        { name: 'SUB_DT',       type: 'string' },
        { name: 'RCV_USR_NM',   type: 'string' },
        { name: 'RCV_DT',       type: 'string' },
        { name: 'RCV_COMMENT',  type: 'string' },
        { name: 'TECH_USR_NM',  type: 'string' },
        { name: 'TECH_DT',      type: 'string' },
        { name: 'TECH_COMMENT', type: 'string' },
        { name: 'WAIT_DAYS',    type: 'int',    allowNull: true },
        { name: 'MY_TURN_YN',   type: 'string' },
        /* 첨부 보유 여부. 목록의 '첨부서류' 칸 표시용 */
        { name: 'FILE_CNT',     type: 'int' },
        { name: 'MSDS_YN',      type: 'string' },
        { name: 'TDS_YN',       type: 'string' },
        { name: 'COA_YN',       type: 'string' },
        { name: 'VER_TOKEN',    type: 'string' }
    ]
});
