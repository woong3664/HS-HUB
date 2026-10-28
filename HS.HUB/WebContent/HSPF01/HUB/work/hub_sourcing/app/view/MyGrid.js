/*
 * 소싱요청 목록
 *   조회 전용. 편집은 상세 팝업(WinDetail)에서만 한다.
 *
 *   [컬럼 구성]
 *     업무에서 실제로 보는 순서로 앞쪽 9개만 노출하고 나머지는 숨긴다.
 *     숨긴 컬럼은 헤더 메뉴 > 컬럼 에서 켤 수 있다(데이터는 그대로 내려온다).
 *
 *   [그리드 필터]
 *     검색조건의 '내 요청만' 체크박스를 없애고 여기로 옮겼다.
 *     요청자 컬럼 필터에서 본인을 고르면 같은 결과를 볼 수 있고,
 *     요청부서/품목그룹/업무진행현황도 같은 방식으로 걸러진다.
 *     서버 재조회 없이 이미 내려온 목록에서 거르는 로컬 필터다.
 */
Ext.define('HUB_SOURCING.view.MyGrid', {
    extend: 'Ext.grid.Panel',
    alias: 'widget.myGrid',

    requires: [
        'Ext.view.Table',
        'Ext.grid.column.RowNumberer',
        'Ext.grid.plugin.Exporter',
        'Ext.grid.plugin.Clipboard',
        'Ext.grid.filters.Filters',
        'Ext.toolbar.Paging'
    ],

    id: 'myGrid',
    cls: 'hub-grid',
    header: false,
    store: 'MyStore',
    columnLines: true,

    viewConfig: {
        emptyText: '<div style="padding:40px;text-align:center;color:#74819a">조회된 소싱요청이 없습니다.</div>',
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
            /*
             * 필터를 걸면 보이는 행 수가 달라진다. 툴바의 건수 표시가
             * 조회 직후 값에 묶여 있으면 실제와 어긋나므로 같이 갱신한다.
             */
            g.getStore().on('filterchange', function (st) {
                var cnt = Ext.getCmp('gridCnt');
                if (cnt) { cnt.setHtml(st.getCount() + ' 건'); }
            });
        }
    },

    columns: [
        { xtype: 'rownumberer', align: 'center', width: 40 },

        {
            dataIndex: 'INSRT_DT', text: '접수일', width: 100, align: 'center',
            filter: { type: 'string' }
        },
        {
            dataIndex: 'SRC_NO', text: '요청번호', width: 110, tdCls: 'hub-cell-docno',
            filter: { type: 'string' }
        },
        {
            dataIndex: 'REQ_DEPT_NM', text: '요청부서', width: 110,
            filter: { type: 'list' }
        },
        {
            dataIndex: 'REQ_USR_NM', text: '요청자', width: 90, align: 'center',
            filter: { type: 'list' }
        },
        {
            dataIndex: 'CAT_NM', text: '품목그룹', width: 100, align: 'center',
            filter: { type: 'list' }
        },
        {
            dataIndex: 'ITEM_NM', text: '품목명', width: 160,
            filter: { type: 'string' }
        },
        {
            dataIndex: 'TITLE', text: '제목', flex: 1, minWidth: 220,
            filter: { type: 'string' }
        },
        {
            dataIndex: 'STAT_NM', text: '업무진행현황', width: 110, align: 'center',
            filter: { type: 'list' },
            renderer: function (v, m, r) { return HubUtil.badge(v, r.get('STAT_CLS')); }
        },
        {
            dataIndex: 'INTRO_CNT', text: '관련 공급사 요청 현황', width: 150, align: 'center',
            renderer: function (v) { return v > 0 ? v + '개사' : ''; }
        },

        /* 기본 숨김. 필요하면 헤더 메뉴 > 컬럼 에서 켠다. */
        {
            dataIndex: 'REQ_QTY', text: '요청수량', width: 100, align: 'right', hidden: true,
            renderer: function (v, m, r) {
                if (v === null || v === '' || v === undefined) { return ''; }
                return HubUtil.num(v) + (r.get('UOM') ? ' ' + r.get('UOM') : '');
            }
        },
        { dataIndex: 'NEED_DT', text: '필요일', width: 95, align: 'center', hidden: true },
        { dataIndex: 'REQ_DT', text: '승인요청일시', width: 130, align: 'center', hidden: true },
        { dataIndex: 'APPR_USR_NM', text: '처리자', width: 90, align: 'center', hidden: true },
        {
            dataIndex: 'PROP_CNT', text: '접수제안', width: 80, align: 'center', hidden: true,
            renderer: function (v) { return v > 0 ? v + '건' : ''; }
        },
        {
            dataIndex: 'APPR_COMMENT', text: '처리의견', width: 220, hidden: true,
            renderer: function (v, m) {
                if (!v) { return ''; }
                m.tdAttr = 'data-qtip="' + Ext.String.htmlEncode(v) + '"';
                return Ext.String.htmlEncode(v);
            }
        },

        /* 화면 로직용 숨김 컬럼 */
        { dataIndex: 'STAT_CD', hidden: true, ignoreExport: true },
        { dataIndex: 'EDITABLE_YN', hidden: true, ignoreExport: true },
        { dataIndex: 'VER_TOKEN', hidden: true, ignoreExport: true }
    ]
});
