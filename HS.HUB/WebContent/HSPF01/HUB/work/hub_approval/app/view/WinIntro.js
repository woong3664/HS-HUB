/*
 * 공급사 소개요청 팝업
 *
 *   위 : 소개요청 대상 후보 (이미 요청한 곳은 서버가 제외해 내려준다)
 *   아래 : 현재 소개요청 현황 (제안 접수 전이면 취소 가능)
 *
 *   여러 공급사를 선택해 한 번에 요청한다. 서버가 한 트랜잭션으로 처리하므로
 *   일부만 발송되는 상태가 생기지 않는다.
 */
Ext.define('HUB_APPROVAL.view.WinIntro', {
    extend: 'Ext.window.Window',
    alias: 'widget.winintro',

    requires: [
        'Ext.grid.Panel',
        'Ext.form.field.Text',
        'Ext.form.field.Date',
        'Ext.form.field.TextArea',
        'Ext.selection.CheckboxModel',
        'Ext.toolbar.Toolbar'
    ],

    cls: 'hub-win',
    title: '공급사 소개요청',
    modal: true,
    width: 900,
    height: 660,
    layout: { type: 'vbox', align: 'stretch' },
    closeAction: 'destroy',

    config: {
        record: null
    },

    initComponent: function () {
        var me = this;

        me.items = [
            {
                xtype: 'component',
                itemId: 'srcInfo',
                padding: '10 14',
                style: 'background:#f6f8fb;border-bottom:1px solid #e3e8ef',
                html: ''
            },
            {
                xtype: 'toolbar',
                padding: '6 10',
                items: [
                    {
                        xtype: 'textfield',
                        itemId: 'bpKeyword',
                        width: 260,
                        emptyText: '공급사명 / 코드 검색',
                        listeners: {
                            specialkey: function (f, e) {
                                if (e.getKey() === e.ENTER) { f.up('window').loadBp(); }
                            }
                        }
                    },
                    {
                        text: '검색',
                        glyph: 'xf002@FontAwesome',
                        handler: function (b) { b.up('window').loadBp(); }
                    },
                    { xtype: 'container', flex: 1 },
                    {
                        xtype: 'datefield',
                        itemId: 'dueDt',
                        fieldLabel: '회신기한',
                        labelWidth: 65,
                        width: 200,
                        format: 'Y-m-d',
                        listeners: {
                            render: function (f) {
                                // 기본 2주
                                f.setValue(Ext.Date.add(new Date(), Ext.Date.DAY, 14));
                            }
                        }
                    }
                ]
            },
            {
                xtype: 'grid',
                itemId: 'bpGrid',
                cls: 'hub-grid',
                flex: 1,
                margin: '0 10',
                store: 'BpStore',
                header: false,
                columnLines: true,
                selModel: { type: 'checkboxmodel', mode: 'MULTI' },
                viewConfig: {
                    emptyText: '<div style="padding:30px;text-align:center;color:#74819a">요청 가능한 공급사가 없습니다.</div>',
                    deferEmptyText: false
                },
                columns: [
                    { dataIndex: 'BP_CD', text: '공급사코드', width: 110, align: 'center' },
                    { dataIndex: 'BP_NM', text: '공급사명', flex: 1, minWidth: 200 },
                    { dataIndex: 'ORIGIN', text: '원산지/국가', width: 110, align: 'center' },
                    { dataIndex: 'MAKER', text: '제조사', width: 150 },
                    { dataIndex: 'EMAIL', text: '이메일', width: 180 },
                    { dataIndex: 'TEL_NO', text: '연락처', width: 130 }
                ]
            },
            {
                xtype: 'textarea',
                itemId: 'introRemark',
                margin: '8 10 0 10',
                height: 58,
                fieldLabel: '요청 메모',
                labelWidth: 70,
                maxLength: 1000,
                enforceMaxLength: true,
                emptyText: '공급사에 전달할 참고사항 (선택)'
            },
            {
                xtype: 'grid',
                itemId: 'introGrid',
                cls: 'hub-grid',
                height: 190,
                margin: '8 10 10 10',
                store: 'IntroStore',
                title: '현재 소개요청 현황',
                columnLines: true,
                viewConfig: {
                    emptyText: '<div style="padding:20px;text-align:center;color:#74819a">아직 소개요청한 공급사가 없습니다.</div>',
                    deferEmptyText: false
                },
                columns: [
                    { dataIndex: 'BP_CD', text: '공급사코드', width: 110, align: 'center' },
                    { dataIndex: 'BP_NM', text: '공급사명', flex: 1, minWidth: 180 },
                    {
                        dataIndex: 'INTRO_STAT_NM', text: '진행상태', width: 90, align: 'center',
                        renderer: function (v, m, r) { return HubUtil.badge(v, r.get('INTRO_STAT_CLS')); }
                    },
                    { dataIndex: 'INTRO_DT', text: '요청일시', width: 130, align: 'center' },
                    { dataIndex: 'DUE_DT', text: '회신기한', width: 95, align: 'center' },
                    { dataIndex: 'RESP_DT', text: '회신일시', width: 130, align: 'center' },
                    {
                        dataIndex: 'PROP_CNT', text: '제안', width: 60, align: 'center',
                        renderer: function (v) { return v > 0 ? v + '건' : ''; }
                    },
                    {
                        dataIndex: 'REMARK', text: '요청메모', width: 160,
                        renderer: function (v, m) {
                            if (!v) { return ''; }
                            m.tdAttr = 'data-qtip="' + Ext.String.htmlEncode(v) + '"';
                            return Ext.String.htmlEncode(v);
                        }
                    },
                    {
                        xtype: 'actioncolumn', text: '취소', width: 50, align: 'center',
                        items: [{
                            glyph: 'xf00d@FontAwesome',
                            tooltip: '소개요청 취소',
                            isDisabled: function (view, r, c, i, rec) {
                                // 제안이 접수된 공급사는 취소할 수 없다.
                                return rec.get('PROP_CNT') > 0;
                            },
                            handler: function (view, rowIdx, colIdx, item, e, rec) {
                                var win = view.up('window');
                                win.cancelIntro(rec);
                            }
                        }]
                    }
                ]
            }
        ];

        me.buttons = [
            {
                text: '선택 공급사에 소개요청',
                itemId: 'winIntroSendBtn',
                width: 190,
                cls: 'hub-btn-primary',
                handler: function (b) { b.up('window').doIntro(); }
            },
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

        me.setTitle('공급사 소개요청 - ' + rec.get('SRC_NO'));

        var enc = Ext.String.htmlEncode;
        me.down('#srcInfo').setHtml(
            '<div style="font-size:13.5px;font-weight:700;color:#143d6b">' +
                enc(rec.get('TITLE') || '') +
            '</div>' +
            '<div style="font-size:12px;color:#5b6880;margin-top:5px">' +
                '요청번호 ' + enc(rec.get('SRC_NO')) +
                ' &nbsp;|&nbsp; 품목 ' + enc(rec.get('ITEM_NM') || '-') +
                ' &nbsp;|&nbsp; 요청부서 ' + enc(rec.get('REQ_DEPT_NM') || '-') +
                ' &nbsp;|&nbsp; 필요일 ' + enc(rec.get('NEED_DT') || '-') +
            '</div>'
        );

        me.loadBp();
        me.loadIntro();
    },

    onDone: Ext.emptyFn,

    loadBp: function () {
        var me = this;
        var rec = me.getRecord();
        var store = Ext.getStore('BpStore');

        store.load({
            params: {
                V_SRC_NO: rec.get('SRC_NO'),
                V_KEYWORD: me.down('#bpKeyword').getValue() || ''
            },
            callback: function (recs, op, success) {
                HubUtil.afterLoad(store, success, op);
            }
        });
    },

    loadIntro: function () {
        var me = this;
        var rec = me.getRecord();
        var store = Ext.getStore('IntroStore');

        store.load({
            params: { V_SRC_NO: rec.get('SRC_NO') },
            callback: function (recs, op, success) {
                HubUtil.afterLoad(store, success, op);
            }
        });
    },

    doIntro: function () {
        var me = this;
        var rec = me.getRecord();
        var sel = me.down('#bpGrid').getSelection();

        if (!sel || sel.length === 0) {
            Ext.Msg.alert('확인', '소개요청할 공급사를 선택하세요.');
            return;
        }

        var codes = Ext.Array.map(sel, function (r) { return r.get('BP_CD'); });

        HubUtil.action({
            url: 'sql/HUB_APPROVAL.jsp',
            confirm: '공급사 ' + codes.length + '곳에 소개요청을 발송하시겠습니까?',
            mask: me,
            params: {
                V_TYPE: 'INTRO',
                V_SRC_NO: rec.get('SRC_NO'),
                V_BP_CD: codes.join(','),
                V_DUE_DT: HubUtil.ymd(me.down('#dueDt').getValue()),
                V_COMMENT: me.down('#introRemark').getValue() || ''
                /*
                 * 낙관적 락 토큰을 보내지 않는다.
                 * 소개요청은 공급사를 덧붙이는 멱등 연산이고, 프로시저가 헤더 상태를
                 * APR|INTRO 로 검증한다. 한 팝업에서 두 번 요청하면 첫 요청이 헤더
                 * UPDT_DT 를 바꿔 두 번째가 자기 자신 때문에 충돌로 잡힌다.
                 */
            },
            success: function () {
                // 헤더 상태가 INTRO 로 바뀌므로 목록과 팝업 두 그리드를 모두 새로 읽는다.
                me.onDone();
                me.loadBp();
                me.loadIntro();
                me.down('#bpGrid').getSelectionModel().deselectAll();
            }
        });
    },

    cancelIntro: function (introRec) {
        var me = this;
        var rec = me.getRecord();

        HubUtil.action({
            url: 'sql/HUB_APPROVAL.jsp',
            confirm: '[' + introRec.get('BP_NM') + '] 소개요청을 취소하시겠습니까?',
            mask: me,
            params: {
                V_TYPE: 'INTRO_D',
                V_SRC_NO: rec.get('SRC_NO'),
                V_BP_CD: introRec.get('BP_CD')
            },
            success: function () {
                me.onDone();
                me.loadBp();
                me.loadIntro();
            }
        });
    }
});
