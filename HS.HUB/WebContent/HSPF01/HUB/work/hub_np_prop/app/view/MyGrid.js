/*
 * 신규 제품 제안 목록
 *   조회 전용. 편집은 상세 팝업(WinDetail)에서만 한다.
 *
 *   [컬럼 구성]  소싱 요청 목록과 같은 방식
 *     업무에서 실제로 보는 순서로 앞쪽만 노출하고 나머지는 숨긴다.
 *     '구매팀 접수' / '기술팀 승인' 은 공급사가 자기 제안이 어디까지 갔는지
 *     목록에서 바로 보게 하려고 앞쪽에 둔다.
 */
Ext.define('HUB_NP_PROP.view.MyGrid', {
    extend: 'Ext.grid.Panel',
    alias: 'widget.myGrid',

    requires: [
        'Ext.view.Table',
        'Ext.grid.column.RowNumberer',
        'Ext.grid.plugin.Exporter',
        'Ext.grid.plugin.Clipboard',
        'Ext.grid.filters.Filters'
    ],

    id: 'myGrid',
    cls: 'hub-grid',
    header: false,
    store: 'MyStore',
    columnLines: true,

    viewConfig: {
        emptyText: '<div style="padding:40px;text-align:center;color:#74819a">작성한 신규 제품 제안이 없습니다.</div>',
        deferEmptyText: false,
        enableTextSelection: true
    },

    plugins: [
        { ptype: 'gridexporter' },
        { ptype: 'clipboard' },
        /* locale-ko.js 가 이 메뉴 문구는 번역하지 않는다. 직접 넣는다. */
        { ptype: 'gridfilters', menuFilterText: '필터' }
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

    listeners: {
        afterrender: function (g) {
            // 필터를 걸면 보이는 행 수가 달라진다. 건수 표시도 같이 갱신한다.
            g.getStore().on('filterchange', function (st) {
                var cnt = Ext.getCmp('gridCnt');
                if (cnt) { cnt.setHtml(st.getCount() + ' 건'); }
            });
        }
    },

    columns: [
        { xtype: 'rownumberer', align: 'center', width: 40 },

        {
            dataIndex: 'INSRT_DT', text: '작성일', width: 100, align: 'center',
            filter: { type: 'string' }
        },
        {
            dataIndex: 'NP_NO', text: '제안번호', width: 110, tdCls: 'hub-cell-docno',
            filter: { type: 'string' }
        },
        {
            dataIndex: 'CAT_NM', text: '품목그룹', width: 100, align: 'center',
            filter: { type: 'list' }
        },
        {
            dataIndex: 'PROD_NM', text: '제품명', flex: 1, minWidth: 220,
            filter: { type: 'string' }
        },
        {
            dataIndex: 'MAKER', text: '제조사', width: 130,
            filter: { type: 'string' }
        },
        { dataIndex: 'MODEL_NO', text: '모델/규격', width: 130 },
        {
            dataIndex: 'STAT_NM', text: '업무진행현황', width: 110, align: 'center',
            filter: { type: 'list' },
            renderer: function (v, m, r) { return HubUtil.badge(v, r.get('STAT_CLS')); }
        },
        {
            /* 첨부 3종 보유 표시(☑/☐). 실제 파일은 상세 팝업의 첨부서류에서 내려받는다. */
            dataIndex: 'FILE_CNT', text: '첨부서류', width: 170, align: 'center', sortable: false,
            renderer: function (v, m, r) {
                return HubUtil.docChip('MSDS', r.get('MSDS_YN')) +
                    HubUtil.docChip('TDS', r.get('TDS_YN')) +
                    HubUtil.docChip('COA', r.get('COA_YN'));
            }
        },
        { dataIndex: 'RCV_RESULT', text: '구매팀 접수', width: 95, align: 'center' },
        { dataIndex: 'TECH_RESULT', text: '기술팀 승인', width: 95, align: 'center' },

        /* 기본 숨김. 필요하면 헤더 메뉴 > 컬럼 에서 켠다. */
        { dataIndex: 'ORIGIN', text: '원산지', width: 90, align: 'center', hidden: true },
        {
            dataIndex: 'UNIT_PRC', text: '단가', width: 110, align: 'right', hidden: true,
            renderer: function (v, m, r) {
                if (v === null || v === '' || v === undefined) { return ''; }
                return HubUtil.num(v) + (r.get('CURR_CD') ? ' ' + r.get('CURR_CD') : '');
            }
        },
        {
            dataIndex: 'MOQ', text: 'MOQ', width: 100, align: 'right', hidden: true,
            renderer: function (v, m, r) {
                if (v === null || v === '' || v === undefined) { return ''; }
                return HubUtil.num(v) + (r.get('UOM') ? ' ' + r.get('UOM') : '');
            }
        },
        {
            dataIndex: 'LEAD_TIME', text: '리드타임', width: 80, align: 'center', hidden: true,
            renderer: function (v) { return (v === null || v === '' || v === undefined) ? '' : v + '일'; }
        },
        { dataIndex: 'SUB_DT', text: '제출일시', width: 130, align: 'center', hidden: true },
        { dataIndex: 'REQ_USR_NM', text: '작성자', width: 90, align: 'center', hidden: true },

        /* 화면 로직용 숨김 컬럼 */
        { dataIndex: 'STAT_CD', hidden: true, ignoreExport: true },
        { dataIndex: 'EDITABLE_YN', hidden: true, ignoreExport: true },
        { dataIndex: 'VER_TOKEN', hidden: true, ignoreExport: true }
    ]
});
