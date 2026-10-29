/*
 * 공급사 계정 추가/수정 시 거래처 검색
 *   B_BIZ_HSPF 의 공급사(BIZ_TYPE S/T) 중 사용 중인 곳. 서버가 200건으로 자른다.
 */
Ext.define('HUB_USER.store.BpStore', {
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
            fields: ['BP_CD', 'BP_NM', 'BP_REGNO', { name: 'USR_CNT', type: 'int' }],
            autoLoad: false,
            proxy: {
                type: 'ajax',
                url: 'sql/HUB_USER.jsp',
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
