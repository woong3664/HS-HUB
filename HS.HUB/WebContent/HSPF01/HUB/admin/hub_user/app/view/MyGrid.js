/*
 * 사용자 관리 목록
 *   서버가 구매 -> 기술 -> 공급사, 거래처, 아이디 순으로 내려준다.
 */
Ext.define('HUB_USER.view.MyGrid', {
    extend: 'Ext.grid.Panel',
    alias: 'widget.myGrid',

    requires: [
        'Ext.view.Table',
        'Ext.grid.column.RowNumberer',
        'Ext.grid.plugin.Exporter',
        'Ext.grid.plugin.Clipboard'
    ],

    id: 'myGrid',
    cls: 'hub-grid',
    header: false,
    store: 'MyStore',
    columnLines: true,

    viewConfig: {
        emptyText: '<div style="padding:40px;text-align:center;color:#74819a">조회된 사용자가 없습니다.</div>',
        deferEmptyText: false,
        enableTextSelection: true,
        getRowClass: function (rec) {
            return rec.get('USE_YN') === 'N' ? 'hub-row-late' : '';
        }
    },

    plugins: [
        { ptype: 'gridexporter' },
        { ptype: 'clipboard' }
    ],

    config: {
        tbar: [
            { xtype: 'component', id: 'gridCnt', html: '0 건', style: 'font-size:12px;color:#74819a' },
            { xtype: 'container', flex: 1 },
            {
                xtype: 'button',
                id: 'xlsxDown',
                glyph: 'xf1c3@FontAwesome',
                text: '엑셀',
                cfg: { type: 'excel07', ext: 'xlsx' }
            }
        ]
    },

    columns: [
        { xtype: 'rownumberer', align: 'center', width: 45 },

        {
            dataIndex: 'GRP_CD', text: '권한', width: 80, align: 'center',
            renderer: function (v) { return HUB_USER.controller.MyController.grpBadge(v); },
            exportRenderer: function (v) { return HUB_USER.controller.MyController.GRP_NM[v] || ''; }
        },
        { dataIndex: 'USR_ID', text: '아이디', width: 130, tdCls: 'hub-cell-docno' },
        { dataIndex: 'USR_NM', text: '이름', width: 160 },
        { dataIndex: 'BP_CD', text: '거래처', width: 70, align: 'center' },
        { dataIndex: 'BP_NM', text: '거래처명', flex: 1, minWidth: 180 },
        { dataIndex: 'DEPT_NM', text: '부서', width: 110 },
        { dataIndex: 'ROLE_CD', text: '롤', width: 105, align: 'center', hidden: true },
        { dataIndex: 'HAND_TEL', text: '휴대폰', width: 120, align: 'center' },
        { dataIndex: 'TEL_NO', text: '전화', width: 120, align: 'center' },
        { dataIndex: 'EMAIL', text: '이메일', width: 200 },
        {
            dataIndex: 'USE_YN', text: '사용', width: 75, align: 'center',
            renderer: function (v) {
                return v === 'Y' ? HubUtil.badge('사용', 'b-done') : HubUtil.badge('사용안함', 'b-urgent');
            },
            exportRenderer: function (v) { return v === 'Y' ? '사용' : '사용안함'; }
        },
        { dataIndex: 'INSRT_DT', text: '등록일시', width: 125, align: 'center' },
        {
            text: '최종수정',
            hidden: true,
            columns: [
                { dataIndex: 'UPDT_USR_ID', text: '수정자', width: 100, align: 'center' },
                { dataIndex: 'UPDT_DT', text: '수정일시', width: 125, align: 'center' }
            ]
        }
    ]
});
