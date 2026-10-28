/* 제안 첨부파일 목록 */
Ext.define('HUB_PRODUCT.store.FileStore', {
    extend: 'Ext.data.Store',

    requires: [
        'Ext.data.proxy.Ajax',
        'Ext.data.reader.Json'
    ],

    constructor: function (cfg) {
        var me = this;
        cfg = cfg || {};
        me.callParent([Ext.apply({
            storeId: 'FileStore',
            fields: [
                'PROP_NO', 'TYPE_CD', 'TYPE_NM', 'SEQ',
                'FILE_NAME', 'FILE_IN_SYSTEM_NM', 'INSRT_USR_ID', 'INSRT_DT',
                { name: 'FILE_SIZE', type: 'int' }
            ],
            autoLoad: false,
            proxy: {
                type: 'ajax',
                url: 'sql/HUB_PRODUCT_FILE.jsp',
                actionMethods: { read: 'POST' },
                extraParams: { V_TYPE: 'S' },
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
