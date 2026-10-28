/*
 * 소개요청 대상 공급사 후보
 *   프로시저에서 이미 요청한 공급사를 제외해 내려주므로
 *   화면에서 중복 제거 로직을 들고 있지 않는다.
 */
Ext.define('HUB_APPROVAL.store.BpStore', {
    extend: 'Ext.data.Store',

    requires: [
        'Ext.data.proxy.Ajax',
        'Ext.data.reader.Json'
    ],

    constructor: function (cfg) {
        var me = this;
        cfg = cfg || {};
        me.callParent([Ext.apply({
            storeId: 'BpStore',
            fields: ['BP_CD', 'BP_NM', 'ORIGIN', 'MAKER', 'EMAIL', 'TEL_NO'],
            autoLoad: false,
            proxy: {
                type: 'ajax',
                url: 'sql/HUB_APPROVAL.jsp',
                actionMethods: { read: 'POST' },
                extraParams: { V_TYPE: 'S_BP' },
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
