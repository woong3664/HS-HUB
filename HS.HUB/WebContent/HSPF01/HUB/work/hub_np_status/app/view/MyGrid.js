/*
 * 신규 제품 제안 현황 목록
 *
 *   '구매팀 접수' / '기술팀 승인' 두 단계를 컬럼 묶음으로 나란히 보여준다.
 *   공급사와 구매팀이 기술팀 승인 여부를 확인하는 곳이 여기다.
 *
 *   그리드 필터(공급사/품목그룹/상태 등)는 소싱 요청 목록과 같은 로컬 필터다.
 */
Ext.define('HUB_NP_STATUS.view.MyGrid', {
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
        emptyText: '<div style="padding:40px;text-align:center;color:#74819a">조회된 신규 제품 제안이 없습니다.</div>',
        deferEmptyText: false,
        enableTextSelection: true
    },

    plugins: [
        { ptype: 'gridexporter' },
        { ptype: 'clipboard' },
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
            g.getStore().on('filterchange', function (st) {
                HUB_NP_STATUS.controller.MyController.showCount(st);
            });
        }
    },

    columns: [
        { xtype: 'rownumberer', align: 'center', width: 40 },

        {
            dataIndex: 'NP_NO', text: '제안번호', width: 110, tdCls: 'hub-cell-docno',
            filter: { type: 'string' }
        },
        {
            dataIndex: 'STAT_NM', text: '업무진행현황', width: 110, align: 'center',
            filter: { type: 'list' },
            renderer: function (v, m, r) { return HubUtil.badge(v, r.get('STAT_CLS')); }
        },
        {
            dataIndex: 'BP_NM', text: '공급사', width: 150,
            filter: { type: 'list' }
        },
        {
            dataIndex: 'CAT_NM', text: '품목그룹', width: 100, align: 'center',
            filter: { type: 'list' }
        },
        {
            dataIndex: 'PROD_NM', text: '제품명', flex: 1, minWidth: 200,
            filter: { type: 'string' }
        },
        { dataIndex: 'MAKER', text: '제조사', width: 120 },
        {
            /* 첨부 3종 보유 표시(☑/☐). 실제 파일은 상세 팝업의 첨부서류에서 내려받는다. */
            dataIndex: 'FILE_CNT', text: '첨부서류', width: 170, align: 'center', sortable: false,
            renderer: function (v, m, r) {
                return HubUtil.docChip('MSDS', r.get('MSDS_YN')) +
                    HubUtil.docChip('TDS', r.get('TDS_YN')) +
                    HubUtil.docChip('COA', r.get('COA_YN'));
            }
        },
        { dataIndex: 'SUB_DT', text: '제출일시', width: 130, align: 'center' },
        {
            text: '구매팀 접수',
            columns: [
                {
                    dataIndex: 'RCV_RESULT', text: '결과', width: 70, align: 'center',
                    renderer: function (v) {
                        if (v === '미접수') { return '<span style="color:#d33a3a;font-weight:700">' + v + '</span>'; }
                        return v || '';
                    }
                },
                { dataIndex: 'RCV_USR_NM', text: '처리자', width: 80, align: 'center' },
                { dataIndex: 'RCV_DT', text: '처리일시', width: 125, align: 'center' }
            ]
        },
        {
            text: '기술팀 승인',
            columns: [
                {
                    dataIndex: 'TECH_RESULT', text: '결과', width: 70, align: 'center',
                    renderer: function (v) {
                        if (v === '승인')   { return '<span style="color:#1f9d57;font-weight:700">' + v + '</span>'; }
                        if (v === '미승인') { return '<span style="color:#d33a3a;font-weight:700">' + v + '</span>'; }
                        return v || '';
                    }
                },
                { dataIndex: 'TECH_USR_NM', text: '처리자', width: 80, align: 'center' },
                { dataIndex: 'TECH_DT', text: '처리일시', width: 125, align: 'center' }
            ]
        },

        /* 기본 숨김 */
        { dataIndex: 'MODEL_NO', text: '모델/규격', width: 130, hidden: true },
        { dataIndex: 'ORIGIN', text: '원산지', width: 90, align: 'center', hidden: true },
        {
            dataIndex: 'UNIT_PRC', text: '단가', width: 110, align: 'right', hidden: true,
            renderer: function (v, m, r) {
                if (v === null || v === '' || v === undefined) { return ''; }
                return HubUtil.num(v) + (r.get('CURR_CD') ? ' ' + r.get('CURR_CD') : '');
            }
        },
        { dataIndex: 'INSRT_DT', text: '작성일', width: 95, align: 'center', hidden: true },

        { dataIndex: 'STAT_CD', hidden: true, ignoreExport: true },
        { dataIndex: 'VER_TOKEN', hidden: true, ignoreExport: true }
    ]
});
