/*
 * 신규제품 승인 관리 목록
 *   프로시저가 '내 차례(MY_TURN_YN)' -> 제출일시 순으로 정렬해 내려준다.
 *   화면에서 다시 정렬하지 않고 그 순서를 그대로 쓴다.
 */
Ext.define('HUB_NP_APPROVAL.view.MyGrid', {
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
        emptyText: '<div style="padding:40px;text-align:center;color:#74819a">조회된 신규 제품 제안이 없습니다.</div>',
        deferEmptyText: false,
        enableTextSelection: true,
        getRowClass: function (rec) {
            // 내 판단을 3일 이상 기다린 건은 행을 옅게 강조한다.
            if (rec.get('MY_TURN_YN') === 'Y' && rec.get('WAIT_DAYS') >= 3) {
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

        { dataIndex: 'NP_NO', text: '제안번호', width: 110, tdCls: 'hub-cell-docno' },
        {
            dataIndex: 'STAT_NM', text: '상태', width: 90, align: 'center',
            renderer: function (v, m, r) { return HubUtil.badge(v, r.get('STAT_CLS')); }
        },
        {
            dataIndex: 'WAIT_DAYS', text: '대기', width: 60, align: 'center',
            renderer: function (v, m, r) {
                return r.get('MY_TURN_YN') === 'Y' ? HubUtil.waitDays(v) : '';
            }
        },
        { dataIndex: 'BP_NM', text: '공급사', width: 150 },
        { dataIndex: 'CAT_NM', text: '품목그룹', width: 90, align: 'center' },
        { dataIndex: 'PROD_NM', text: '제품명', flex: 1, minWidth: 200 },
        { dataIndex: 'MAKER', text: '제조사', width: 120 },
        { dataIndex: 'MODEL_NO', text: '모델/규격', width: 120 },
        {
            dataIndex: 'UNIT_PRC', text: '단가', width: 110, align: 'right',
            renderer: function (v, m, r) {
                if (v === null || v === '' || v === undefined) { return ''; }
                return HubUtil.num(v) + (r.get('CURR_CD') ? ' ' + r.get('CURR_CD') : '');
            }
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
        { dataIndex: 'SUB_DT', text: '제출일시', width: 130, align: 'center' },
        {
            text: '구매팀 접수',
            columns: [
                { dataIndex: 'RCV_USR_NM', text: '처리자', width: 80, align: 'center' },
                { dataIndex: 'RCV_DT', text: '처리일시', width: 125, align: 'center' }
            ]
        },
        {
            text: '기술팀 승인',
            columns: [
                { dataIndex: 'TECH_USR_NM', text: '처리자', width: 80, align: 'center' },
                { dataIndex: 'TECH_DT', text: '처리일시', width: 125, align: 'center' }
            ]
        },

        { dataIndex: 'STAT_CD', hidden: true, ignoreExport: true },
        { dataIndex: 'MY_TURN_YN', hidden: true, ignoreExport: true },
        { dataIndex: 'VER_TOKEN', hidden: true, ignoreExport: true }
    ]
});
