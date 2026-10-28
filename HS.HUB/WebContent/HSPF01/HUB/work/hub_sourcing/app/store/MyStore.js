/*
 * 소싱요청 조회 스토어
 *
 *   읽기 전용이다. 등록/수정/삭제/상태전이는 store.sync() 가 아니라
 *   액션 단위 POST(HubUtil.action)로 처리한다.
 *   - 상태 전이 업무라 그리드 셀 일괄 편집 모델이 맞지 않는다.
 *   - sync() 의 data JSON 문자열 치환/디코딩 경로에서 값이 깨지는 위험을 없앤다.
 *   - 서버가 액션별로 상태 전이를 검증하고 이력을 남길 수 있다.
 */
Ext.define('HUB_SOURCING.store.MyStore', {
    extend: 'Ext.data.Store',

    requires: [
        'HUB_SOURCING.model.MyModel',
        'Ext.data.proxy.Ajax',
        'Ext.data.reader.Json'
    ],

    constructor: function (cfg) {
        var me = this;
        cfg = cfg || {};
        me.callParent([Ext.apply({
            storeId: 'MyStore',
            model: 'HUB_SOURCING.model.MyModel',
            autoLoad: false,
            remoteSort: false,
            proxy: {
                type: 'ajax',
                url: 'sql/HUB_SOURCING.jsp',
                actionMethods: { read: 'POST' },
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
