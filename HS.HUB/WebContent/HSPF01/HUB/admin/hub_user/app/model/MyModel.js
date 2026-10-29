/*
 * 사용자 관리 목록 모델
 */
Ext.define('HUB_USER.model.MyModel', {
    extend: 'Ext.data.Model',

    idProperty: 'USR_ID',

    fields: [
        { name: 'USR_ID',      type: 'string' },
        { name: 'USR_NM',      type: 'string' },
        { name: 'GRP_CD',      type: 'string' },
        { name: 'ROLE_CD',     type: 'string' },
        { name: 'BP_CD',       type: 'string' },
        { name: 'BP_NM',       type: 'string' },
        { name: 'DEPT_CD',     type: 'string' },
        { name: 'DEPT_NM',     type: 'string' },
        { name: 'TEL_NO',      type: 'string' },
        { name: 'HAND_TEL',    type: 'string' },
        { name: 'EMAIL',       type: 'string' },
        { name: 'EMAIL_YN',    type: 'string' },
        { name: 'USE_YN',      type: 'string' },
        { name: 'INSRT_DT',    type: 'string' },
        { name: 'UPDT_USR_ID', type: 'string' },
        { name: 'UPDT_DT',     type: 'string' }
    ]
});
