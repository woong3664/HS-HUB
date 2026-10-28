/*
 * 제안을 붙일 수 있는 소싱건
 *   공급사에게는 소개요청 받은 건만 내려온다(프로시저에서 BP_CD 로 제한).
 *   제안 등록 팝업의 소싱건 콤보에서 사용한다.
 */
Ext.define('HUB_PRODUCT.store.SrcStore', {
    extend: 'Ext.data.Store',

    requires: [
        'Ext.data.proxy.Ajax',
        'Ext.data.reader.Json'
    ],

    constructor: function (cfg) {
        var me = this;
        cfg = cfg || {};
        me.callParent([Ext.apply({
            storeId: 'SrcStore',
            fields: [
                'DTL_CD', 'DTL_NM', 'TITLE', 'ITEM_NM', 'SPEC_DESC',
                'NEED_DT', 'DUE_DT', 'INTRO_STAT_CD',
                /* 구매팀이 소개요청 시 남긴 '요청 메모' */
                'INTRO_REMARK'
            ],
            autoLoad: false,
            proxy: {
                type: 'ajax',
                url: 'sql/HUB_PRODUCT.jsp',
                actionMethods: { read: 'POST' },
                extraParams: { V_TYPE: 'S_SRC' },
                timeout: 120000,
                reader: {
                    type: 'json',
                    rootProperty: 'resultList',
                    successProperty: 'success',
                    messageProperty: 'message'
                }
            }
        }, cfg)]);
    }
});
