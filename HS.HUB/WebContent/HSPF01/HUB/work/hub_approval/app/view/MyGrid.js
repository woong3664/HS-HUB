/*
 * 승인관리 목록
 *   프로시저가 미결(REQ) -> 요청일시 순으로 정렬해 내려준다.
 *   화면에서 다시 정렬하지 않고 그 순서를 그대로 쓴다.
 */
Ext.define('HUB_APPROVAL.view.MyGrid', {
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
        emptyText: '<div style="padding:40px;text-align:center;color:#74819a">조회된 소싱요청이 없습니다.</div>',
        deferEmptyText: false,
        enableTextSelection: true,
        getRowClass: function (rec) {
            // 3일 이상 대기 중인 미결 건은 행을 옅게 강조한다.
            if (rec.get('STAT_CD') === 'REQ' && rec.get('WAIT_DAYS') >= 3) {
                return 'hub-row-late';
            }
            return '';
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
        { xtype: 'rownumberer', align: 'center', width: 40 },

        { dataIndex: 'SRC_NO', text: '요청번호', width: 110, tdCls: 'hub-cell-docno' },
        {
            dataIndex: 'STAT_NM', text: '상태', width: 90, align: 'center',
            renderer: function (v, m, r) { return HubUtil.badge(v, r.get('STAT_CLS')); }
        },
        {
            dataIndex: 'WAIT_DAYS', text: '대기', width: 60, align: 'center',
            renderer: function (v, m, r) {
                return r.get('STAT_CD') === 'REQ' ? HubUtil.waitDays(v) : '';
            }
        },
        { dataIndex: 'TITLE', text: '제목', flex: 1, minWidth: 220 },
        { dataIndex: 'CAT_NM', text: '품목그룹', width: 90, align: 'center' },
        { dataIndex: 'ITEM_NM', text: '품목명', width: 150 },
        {
            dataIndex: 'REQ_QTY', text: '요청수량', width: 100, align: 'right',
            renderer: function (v, m, r) {
                if (v === null || v === '' || v === undefined) { return ''; }
                return HubUtil.num(v) + (r.get('UOM') ? ' ' + r.get('UOM') : '');
            }
        },
        { dataIndex: 'NEED_DT', text: '필요일', width: 95, align: 'center' },
        { dataIndex: 'REQ_DEPT_NM', text: '요청부서', width: 110 },
        { dataIndex: 'REQ_USR_NM', text: '요청자', width: 90, align: 'center' },
        { dataIndex: 'REQ_DT', text: '요청일시', width: 130, align: 'center' },
        {
            dataIndex: 'INTRO_CNT', text: '소개요청', width: 80, align: 'center',
            renderer: function (v) { return v > 0 ? v + '개사' : ''; }
        },
        {
            dataIndex: 'PROP_CNT', text: '접수제안', width: 80, align: 'center',
            renderer: function (v) { return v > 0 ? v + '건' : ''; }
        },
        { dataIndex: 'APPR_USR_NM', text: '처리자', width: 90, align: 'center' },
        { dataIndex: 'APPR_DT', text: '처리일시', width: 130, align: 'center' },
        {
            dataIndex: 'APPR_COMMENT', text: '처리의견', width: 220,
            renderer: function (v, m) {
                if (!v) { return ''; }
                m.tdAttr = 'data-qtip="' + Ext.String.htmlEncode(v) + '"';
                return Ext.String.htmlEncode(v);
            }
        },

        { dataIndex: 'STAT_CD', hidden: true, ignoreExport: true },
        { dataIndex: 'VER_TOKEN', hidden: true, ignoreExport: true }
    ]
});
