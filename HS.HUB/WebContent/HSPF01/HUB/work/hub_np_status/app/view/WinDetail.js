/*
 * 신규 제품 제안 현황 - 상세 팝업 (조회 전용)
 *
 *   위 : 제안 내용
 *   중 : 단계별 판단 결과 (구매팀 접수 / 기술팀 승인) 와 의견
 *   아래 : 첨부서류 (MSDS / TDS / COA, 다운로드만) / 처리 이력 (HUB_DOC_HIST_HSPF)
 */
Ext.define('HUB_NP_STATUS.view.WinDetail', {
    extend: 'Ext.window.Window',
    alias: 'widget.windetail',

    requires: [
        'Hub.NpFilePanel',
        'Ext.form.Panel',
        'Ext.form.FieldSet',
        'Ext.form.FieldContainer',
        'Ext.form.field.Display',
        'Ext.grid.Panel'
    ],

    cls: 'hub-win',
    title: '신규 제품 제안 상세',
    modal: true,
    width: 860,
    maxHeight: 760,
    layout: 'fit',
    scrollable: true,
    closeAction: 'destroy',

    config: {
        record: null
    },

    initComponent: function () {
        var me = this;

        me.items = [{
            xtype: 'form',
            bodyPadding: 14,
            scrollable: true,
            defaults: { labelWidth: 90 },
            items: [
                {
                    xtype: 'fieldset',
                    title: '제안 정보',
                    layout: { type: 'vbox', align: 'stretch' },
                    items: [
                        {
                            xtype: 'fieldcontainer',
                            layout: { type: 'hbox', align: 'stretch' },
                            items: [
                                { xtype: 'displayfield', name: 'NP_NO',   fieldLabel: '제안번호', labelWidth: 90, width: 300 },
                                { xtype: 'displayfield', name: 'STAT_NM', fieldLabel: '상태',     labelWidth: 60, flex: 1 }
                            ]
                        },
                        {
                            xtype: 'fieldcontainer',
                            layout: { type: 'hbox', align: 'stretch' },
                            items: [
                                { xtype: 'displayfield', name: 'BP_NM',  fieldLabel: '공급사',   labelWidth: 90, width: 300 },
                                { xtype: 'displayfield', name: 'SUB_DT', fieldLabel: '제출일시', labelWidth: 60, flex: 1 }
                            ]
                        },
                        { xtype: 'displayfield', name: 'PROD_NM', fieldLabel: '제품명' },
                        {
                            xtype: 'fieldcontainer',
                            layout: { type: 'hbox', align: 'stretch' },
                            items: [
                                { xtype: 'displayfield', name: 'CAT_NM',   fieldLabel: '품목그룹',  labelWidth: 90, width: 300 },
                                { xtype: 'displayfield', name: 'MODEL_NO', fieldLabel: '모델/규격', labelWidth: 60, flex: 1 }
                            ]
                        },
                        {
                            xtype: 'fieldcontainer',
                            layout: { type: 'hbox', align: 'stretch' },
                            items: [
                                { xtype: 'displayfield', name: 'MAKER',  fieldLabel: '제조사', labelWidth: 90, width: 300 },
                                { xtype: 'displayfield', name: 'ORIGIN', fieldLabel: '원산지', labelWidth: 60, flex: 1 }
                            ]
                        },
                        {
                            xtype: 'fieldcontainer',
                            layout: { type: 'hbox', align: 'stretch' },
                            items: [
                                { xtype: 'displayfield', name: 'PRC_DISP', fieldLabel: '단가',     labelWidth: 90, width: 300 },
                                { xtype: 'displayfield', name: 'MOQ_DISP', fieldLabel: 'MOQ',      labelWidth: 60, width: 220 },
                                { xtype: 'displayfield', name: 'LT_DISP',  fieldLabel: '리드타임', labelWidth: 60, flex: 1 }
                            ]
                        },
                        { xtype: 'displayfield', name: 'PROD_DESC',  fieldLabel: '제품설명' },
                        { xtype: 'displayfield', name: 'APPLY_DESC', fieldLabel: '적용제안' },
                        { xtype: 'displayfield', name: 'REMARK',     fieldLabel: '비고' }
                    ]
                },
                {
                    xtype: 'fieldset',
                    title: '1차 · 구매팀 접수',
                    layout: { type: 'vbox', align: 'stretch' },
                    items: [
                        {
                            xtype: 'fieldcontainer',
                            layout: { type: 'hbox', align: 'stretch' },
                            items: [
                                { xtype: 'displayfield', name: 'RCV_RESULT', fieldLabel: '결과',   labelWidth: 90, width: 300 },
                                { xtype: 'displayfield', name: 'RCV_BY',     fieldLabel: '처리자', labelWidth: 60, flex: 1 }
                            ]
                        },
                        { xtype: 'displayfield', name: 'RCV_COMMENT', fieldLabel: '의견' }
                    ]
                },
                {
                    xtype: 'fieldset',
                    title: '2차 · 기술팀 승인',
                    layout: { type: 'vbox', align: 'stretch' },
                    items: [
                        {
                            xtype: 'fieldcontainer',
                            layout: { type: 'hbox', align: 'stretch' },
                            items: [
                                { xtype: 'displayfield', name: 'TECH_RESULT', fieldLabel: '결과',   labelWidth: 90, width: 300 },
                                { xtype: 'displayfield', name: 'TECH_BY',     fieldLabel: '처리자', labelWidth: 60, flex: 1 }
                            ]
                        },
                        { xtype: 'displayfield', name: 'TECH_COMMENT', fieldLabel: '의견' }
                    ]
                },
                {
                    /* 조회 전용. 업로드 폼을 만들지 않으므로 이 폼 안에 두어도 된다. */
                    xtype: 'hubnpfilepanel',
                    itemId: 'filePanel',
                    allowUpload: false,
                    gridHeight: 140
                },
                {
                    xtype: 'grid',
                    itemId: 'histGrid',
                    cls: 'hub-grid',
                    title: '처리 이력',
                    height: 200,
                    store: 'HistStore',
                    columnLines: true,
                    viewConfig: {
                        emptyText: '<div style="padding:20px;text-align:center;color:#74819a">이력이 없습니다.</div>',
                        deferEmptyText: false
                    },
                    columns: [
                        { dataIndex: 'ACT_DT', text: '일시', width: 130, align: 'center' },
                        { dataIndex: 'ACT_NM', text: '처리', width: 110, align: 'center' },
                        {
                            dataIndex: 'TO_STAT_NM', text: '변경 후 상태', width: 100, align: 'center',
                            renderer: function (v, m, r) { return HubUtil.badge(v, r.get('TO_STAT_CLS')); }
                        },
                        { dataIndex: 'ACT_USR_NM', text: '처리자', width: 90, align: 'center' },
                        {
                            dataIndex: 'ACT_COMMENT', text: '의견', flex: 1, minWidth: 180,
                            renderer: function (v, m) {
                                if (!v) { return ''; }
                                m.tdAttr = 'data-qtip="' + Ext.String.htmlEncode(v) + '"';
                                return Ext.String.htmlEncode(v);
                            }
                        }
                    ]
                }
            ]
        }];

        me.buttons = [
            {
                text: '닫기',
                width: 90,
                handler: function (b) { b.up('window').close(); }
            }
        ];

        me.callParent(arguments);
    },

    afterRender: function () {
        var me = this;
        me.callParent(arguments);

        var rec = me.getRecord();
        if (!rec) { return; }

        var enc = Ext.String.htmlEncode;
        /* 줄바꿈을 보존해야 설명을 읽을 수 있다. */
        var multi = function (v) { return enc(v || '').replace(/\n/g, '<br>'); };
        var withUnit = function (v, unit) {
            return (v === null || v === '' || v === undefined) ? '' : HubUtil.num(v) + (unit ? ' ' + enc(unit) : '');
        };
        var by = function (nm, dt) { return enc([nm || '', dt || ''].join(' ').trim()); };
        var result = function (v) {
            if (!v) { return '<span style="color:#9fb0c9">-</span>'; }
            var color = (v === '승인' || v === '접수') ? '#1f9d57'
                : (v === '미승인' || v === '미접수') ? '#d33a3a' : '#1f5aa8';
            return '<span style="color:' + color + ';font-weight:700">' + enc(v) + '</span>';
        };

        me.setTitle('신규 제품 제안 상세 - ' + rec.get('NP_NO'));

        var lt = rec.get('LEAD_TIME');
        me.down('form').getForm().setValues({
            NP_NO: rec.get('NP_NO'),
            STAT_NM: HubUtil.badge(rec.get('STAT_NM'), rec.get('STAT_CLS')),
            BP_NM: enc(rec.get('BP_NM') || ''),
            SUB_DT: rec.get('SUB_DT') || '',
            PROD_NM: enc(rec.get('PROD_NM') || ''),
            CAT_NM: enc(rec.get('CAT_NM') || ''),
            MODEL_NO: enc(rec.get('MODEL_NO') || ''),
            MAKER: enc(rec.get('MAKER') || ''),
            ORIGIN: enc(rec.get('ORIGIN') || ''),
            PRC_DISP: withUnit(rec.get('UNIT_PRC'), rec.get('CURR_CD')),
            MOQ_DISP: withUnit(rec.get('MOQ'), rec.get('UOM')),
            LT_DISP: (lt === null || lt === '' || lt === undefined) ? '' : lt + '일',
            PROD_DESC: multi(rec.get('PROD_DESC')),
            APPLY_DESC: multi(rec.get('APPLY_DESC')),
            REMARK: multi(rec.get('REMARK')),
            RCV_RESULT: result(rec.get('RCV_RESULT')),
            RCV_BY: by(rec.get('RCV_USR_NM'), rec.get('RCV_DT')),
            RCV_COMMENT: multi(rec.get('RCV_COMMENT')),
            TECH_RESULT: result(rec.get('TECH_RESULT')),
            TECH_BY: by(rec.get('TECH_USR_NM'), rec.get('TECH_DT')),
            TECH_COMMENT: multi(rec.get('TECH_COMMENT'))
        });

        me.down('#filePanel').setNpNo(rec.get('NP_NO'));

        var store = Ext.getStore('HistStore');
        store.removeAll();
        store.load({
            params: { V_NP_NO: rec.get('NP_NO') },
            callback: function (recs, op, success) {
                HubUtil.afterLoad(store, success, op);
            }
        });
    }
});
