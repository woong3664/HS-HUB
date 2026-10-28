/*
 * 소싱요청 상세 + 승인/반려 처리 팝업
 *
 *   승인/반려는 목록 툴바에서도 되지만, 반려는 의견이 필수이고
 *   승인 전에 요구사양을 읽어야 하므로 여기서 처리하는 것이 정상 경로다.
 *   툴바 버튼은 이 팝업을 여는 단축 경로로 둔다.
 */
Ext.define('HUB_APPROVAL.view.WinDetail', {
    extend: 'Ext.window.Window',
    alias: 'widget.windetail',

    requires: [
        'Ext.form.Panel',
        'Ext.form.FieldSet',
        'Ext.form.FieldContainer',
        'Ext.form.field.Display',
        'Ext.form.field.TextArea'
    ],

    cls: 'hub-win',
    title: '소싱요청 상세',
    modal: true,
    width: 820,
    maxHeight: 720,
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
                    title: '요청 정보',
                    layout: { type: 'vbox', align: 'stretch' },
                    items: [
                        {
                            xtype: 'fieldcontainer',
                            layout: { type: 'hbox', align: 'stretch' },
                            items: [
                                { xtype: 'displayfield', name: 'SRC_NO',   fieldLabel: '요청번호', labelWidth: 90, width: 300 },
                                { xtype: 'displayfield', name: 'STAT_NM',  fieldLabel: '상태',     labelWidth: 60, flex: 1 }
                            ]
                        },
                        { xtype: 'displayfield', name: 'TITLE', fieldLabel: '제목' },
                        { xtype: 'displayfield', name: 'CAT_NM', fieldLabel: '품목그룹' },
                        {
                            xtype: 'fieldcontainer',
                            layout: { type: 'hbox', align: 'stretch' },
                            items: [
                                { xtype: 'displayfield', name: 'ITEM_CD', fieldLabel: '품목코드', labelWidth: 90, width: 300 },
                                { xtype: 'displayfield', name: 'ITEM_NM', fieldLabel: '품목명',   labelWidth: 60, flex: 1 }
                            ]
                        },
                        {
                            xtype: 'fieldcontainer',
                            layout: { type: 'hbox', align: 'stretch' },
                            items: [
                                { xtype: 'displayfield', name: 'REQ_QTY_DISP', fieldLabel: '요청수량', labelWidth: 90, width: 300 },
                                { xtype: 'displayfield', name: 'NEED_DT',      fieldLabel: '필요일',   labelWidth: 60, flex: 1 }
                            ]
                        }
                    ]
                },
                {
                    xtype: 'fieldset',
                    title: '요구 사양 / 비고',
                    layout: { type: 'vbox', align: 'stretch' },
                    items: [
                        { xtype: 'displayfield', name: 'SPEC_DESC', fieldLabel: '요구사양' },
                        { xtype: 'displayfield', name: 'REMARK',    fieldLabel: '비고' }
                    ]
                },
                {
                    xtype: 'fieldset',
                    title: '요청자',
                    layout: { type: 'vbox', align: 'stretch' },
                    items: [
                        {
                            xtype: 'fieldcontainer',
                            layout: { type: 'hbox', align: 'stretch' },
                            items: [
                                { xtype: 'displayfield', name: 'REQ_DEPT_NM', fieldLabel: '요청부서', labelWidth: 90, width: 300 },
                                { xtype: 'displayfield', name: 'REQ_USR_NM',  fieldLabel: '요청자',   labelWidth: 60, flex: 1 }
                            ]
                        },
                        { xtype: 'displayfield', name: 'REQ_DT', fieldLabel: '요청일시' }
                    ]
                },
                {
                    xtype: 'fieldset',
                    itemId: 'actionSet',
                    title: '승인 / 반려',
                    layout: { type: 'vbox', align: 'stretch' },
                    items: [
                        {
                            xtype: 'textarea',
                            name: 'V_COMMENT',
                            fieldLabel: '처리의견',
                            height: 90,
                            maxLength: 1000,
                            enforceMaxLength: true,
                            emptyText: '반려 시 의견은 필수입니다.'
                        }
                    ]
                },
                {
                    xtype: 'fieldset',
                    itemId: 'doneSet',
                    title: '처리 결과',
                    hidden: true,
                    layout: { type: 'vbox', align: 'stretch' },
                    items: [
                        {
                            xtype: 'fieldcontainer',
                            layout: { type: 'hbox', align: 'stretch' },
                            items: [
                                { xtype: 'displayfield', name: 'APPR_USR_NM', fieldLabel: '처리자',   labelWidth: 90, width: 300 },
                                { xtype: 'displayfield', name: 'APPR_DT',     fieldLabel: '처리일시', labelWidth: 60, flex: 1 }
                            ]
                        },
                        { xtype: 'displayfield', name: 'APPR_COMMENT', fieldLabel: '처리의견' }
                    ]
                }
            ]
        }];

        me.buttons = [
            {
                text: '승인',
                itemId: 'winApprBtn',
                width: 100,
                cls: 'hub-btn-ok',
                handler: function (b) { b.up('window').doAction('APPROVE'); }
            },
            {
                text: '반려',
                itemId: 'winRejBtn',
                width: 100,
                cls: 'hub-btn-danger',
                handler: function (b) { b.up('window').doAction('REJECT'); }
            },
            {
                text: '공급사 소개요청',
                itemId: 'winIntroBtn',
                width: 140,
                cls: 'hub-btn-primary',
                hidden: true,
                handler: function (b) {
                    var win = b.up('window');
                    var rec = win.getRecord();
                    win.close();
                    HUB_APPROVAL.controller.MyGridController.openIntro(rec);
                }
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

        var form = me.down('form');
        var enc = Ext.String.htmlEncode;

        me.setTitle('소싱요청 상세 - ' + rec.get('SRC_NO'));

        var qty = rec.get('REQ_QTY');
        form.getForm().setValues({
            SRC_NO: rec.get('SRC_NO'),
            STAT_NM: HubUtil.badge(rec.get('STAT_NM'), rec.get('STAT_CLS')),
            TITLE: enc(rec.get('TITLE') || ''),
            CAT_NM: enc(rec.get('CAT_NM') || ''),
            ITEM_CD: enc(rec.get('ITEM_CD') || ''),
            ITEM_NM: enc(rec.get('ITEM_NM') || ''),
            REQ_QTY_DISP: (qty === null || qty === '' || qty === undefined)
                ? '' : HubUtil.num(qty) + ' ' + enc(rec.get('UOM') || ''),
            NEED_DT: rec.get('NEED_DT') || '',
            /* 줄바꿈을 보존해야 요구사양을 읽을 수 있다. */
            SPEC_DESC: enc(rec.get('SPEC_DESC') || '').replace(/\n/g, '<br>'),
            REMARK: enc(rec.get('REMARK') || '').replace(/\n/g, '<br>'),
            REQ_DEPT_NM: enc(rec.get('REQ_DEPT_NM') || ''),
            REQ_USR_NM: enc(rec.get('REQ_USR_NM') || ''),
            REQ_DT: rec.get('REQ_DT') || '',
            APPR_USR_NM: enc(rec.get('APPR_USR_NM') || ''),
            APPR_DT: rec.get('APPR_DT') || '',
            APPR_COMMENT: enc(rec.get('APPR_COMMENT') || '').replace(/\n/g, '<br>')
        });

        var stat = rec.get('STAT_CD');
        var pending = (stat === 'REQ');
        var approved = (stat === 'APR' || stat === 'INTRO');

        // 미결이 아니면 승인/반려 경로를 없앤다.
        if (!pending) {
            form.down('#actionSet').hide();
            me.down('#winApprBtn').hide();
            me.down('#winRejBtn').hide();
        }
        if (rec.get('APPR_DT')) {
            form.down('#doneSet').show();
        }
        // 승인된 건은 여기서 바로 소개요청으로 넘어갈 수 있게 한다.
        if (approved) {
            me.down('#winIntroBtn').show();
        }
    },

    /* 저장 후 목록 갱신 콜백. 컨트롤러가 넣어준다. */
    onDone: Ext.emptyFn,

    doAction: function (type) {
        var me = this;
        var rec = me.getRecord();
        var form = me.down('form');
        var comment = (form.getForm().getValues().V_COMMENT || '').trim();

        if (type === 'REJECT' && comment.length === 0) {
            Ext.Msg.alert('확인', '반려 의견을 입력하세요.');
            form.down('[name=V_COMMENT]').focus();
            return;
        }

        HubUtil.action({
            url: 'sql/HUB_APPROVAL.jsp',
            confirm: type === 'APPROVE'
                ? '[' + rec.get('SRC_NO') + '] 을(를) 승인하시겠습니까?'
                : '[' + rec.get('SRC_NO') + '] 을(를) 반려하시겠습니까?',
            mask: me,
            params: {
                V_TYPE: type,
                V_SRC_NO: rec.get('SRC_NO'),
                V_COMMENT: comment,
                V_VER_TOKEN: rec.get('VER_TOKEN')
            },
            success: function () {
                me.onDone();
                me.close();
            }
        });
    }
});
