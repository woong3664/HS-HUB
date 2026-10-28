/*
 * 제품제안 목록
 *   MSDS / TDS / COA 보유 여부를 R3 의 ☑/☐ 표기로 한 컬럼에 모아 보여준다.
 */
Ext.define('HUB_PRODUCT.view.MyGrid', {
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
        emptyText: '<div style="padding:40px;text-align:center;color:#74819a">등록된 제품 제안이 없습니다.</div>',
        deferEmptyText: false,
        enableTextSelection: true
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

        { dataIndex: 'PROP_NO', text: '제안번호', width: 110, tdCls: 'hub-cell-docno' },
        {
            dataIndex: 'STAT_NM', text: '상태', width: 90, align: 'center',
            renderer: function (v, m, r) { return HubUtil.badge(v, r.get('STAT_CLS')); }
        },
        { dataIndex: 'PROD_NM', text: '제품명', flex: 1, minWidth: 200 },
        { dataIndex: 'BP_NM', text: '공급사', width: 160 },
        { dataIndex: 'MAKER', text: '제조사', width: 130 },
        { dataIndex: 'ORIGIN', text: '원산지', width: 90, align: 'center' },
        { dataIndex: 'MODEL_NO', text: '모델/규격', width: 130 },
        {
            dataIndex: 'UNIT_PRC', text: '단가', width: 110, align: 'right',
            renderer: function (v, m, r) {
                if (v === null || v === '' || v === undefined) { return ''; }
                return HubUtil.num(v) + (r.get('CURR_CD') ? ' ' + r.get('CURR_CD') : '');
            }
        },
        {
            dataIndex: 'MOQ', text: 'MOQ', width: 100, align: 'right',
            renderer: function (v, m, r) {
                if (v === null || v === '' || v === undefined) { return ''; }
                return HubUtil.num(v) + (r.get('UOM') ? ' ' + r.get('UOM') : '');
            }
        },
        {
            dataIndex: 'LEAD_TIME', text: '리드타임', width: 80, align: 'center',
            renderer: function (v) { return (v === null || v === '' || v === undefined) ? '' : v + '일'; }
        },
        {
            /*
             * 첨부 3종 보유 표시. 정렬/엑셀에는 의미가 없어 dataIndex 를 두지 않고
             * FILE_CNT 를 기준 컬럼으로 쓴다.
             */
            dataIndex: 'FILE_CNT', text: '첨부서류', width: 170, align: 'center', sortable: false,
            renderer: function (v, m, r) {
                return HubUtil.docChip('MSDS', r.get('MSDS_YN')) +
                    HubUtil.docChip('TDS', r.get('TDS_YN')) +
                    HubUtil.docChip('COA', r.get('COA_YN'));
            }
        },
        { dataIndex: 'SRC_NO', text: '소싱번호', width: 110, align: 'center' },
        { dataIndex: 'SRC_TITLE', text: '소싱 제목', width: 200 },
        { dataIndex: 'SUB_DT', text: '제출일시', width: 130, align: 'center' },
        { dataIndex: 'EVAL_USR_NM', text: '평가자', width: 90, align: 'center' },
        { dataIndex: 'EVAL_DT', text: '평가일시', width: 130, align: 'center' },
        {
            dataIndex: 'EVAL_COMMENT', text: '평가의견', width: 220,
            renderer: function (v, m) {
                if (!v) { return ''; }
                m.tdAttr = 'data-qtip="' + Ext.String.htmlEncode(v) + '"';
                return Ext.String.htmlEncode(v);
            }
        },
        { dataIndex: 'INSRT_DT', text: '등록일', width: 95, align: 'center' },

        { dataIndex: 'STAT_CD', hidden: true, ignoreExport: true },
        { dataIndex: 'EDITABLE_YN', hidden: true, ignoreExport: true },
        { dataIndex: 'VER_TOKEN', hidden: true, ignoreExport: true }
    ]
});
