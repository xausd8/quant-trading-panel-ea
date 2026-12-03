// 界面层：控件注册、创建、写值、拖动、折叠与分帧刷新
#ifndef __EA_UI_MQH__
#define __EA_UI_MQH__
#include "EA_Defines.mqh"
// 控件登记表：扁平数组，按下标对应，避免结构体含字符串带来的兼容问题
string ctrlName_控件名[PANEL_CTRL_MAX];
int    ctrlType_控件类型[PANEL_CTRL_MAX];
int    ctrlX_横坐标[PANEL_CTRL_MAX];
int    ctrlY_纵坐标[PANEL_CTRL_MAX];
int    ctrlBaseY_展开纵坐标[PANEL_CTRL_MAX];
int    ctrlW_宽度[PANEL_CTRL_MAX];
int    ctrlH_高度[PANEL_CTRL_MAX];
int    ctrlCount_控件总数=0;
bool   isRolled_是否折叠=false;
int    barX_标题栏横坐标=PANEL_X;
int    barY_标题栏纵坐标=PANEL_Y;
int    barW_标题栏宽度=PANEL_W;
int    barH_标题栏高度=PANEL_TITLE_H;
bool   isDragging_是否拖动中=false;
int    dragLastX_拖动上次横坐标=0;
int    dragLastY_拖动上次纵坐标=0;
int    pendingCmd_待处理命令=CMD_NONE;
// DPI 缩放：全面板只用这一个因子，基准尺寸按 96 DPI 设计
double scale_缩放因子=1;
// 手动整体缩放因子：由输入参数百分比换算，与 DPI 因子相乘
double userScaleFactor_手动缩放因子=1.0;//=uiScalePct_整体缩放百分比/100
bool   scaleReady_缩放已初始化=false;
// 重新读取屏幕 DPI：首次或取值变化时返回真，供调用方决定是否重建
bool UI_ScaleUpdate()
  {
   userScaleFactor_手动缩放因子=(uiScalePct_整体缩放百分比>0)?uiScalePct_整体缩放百分比/100.0:1.0;
   int dpi_屏幕DPI=(int)TerminalInfoInteger(TERMINAL_SCREEN_DPI);
   if(dpi_屏幕DPI<=0)
      dpi_屏幕DPI=96;
   double newScale_新缩放因子=dpi_屏幕DPI/96.0;
   if(scaleReady_缩放已初始化 && MathAbs(newScale_新缩放因子-scale_缩放因子)<0.005)//判断dpi是否变化，更新
      return(false);
   scale_缩放因子=newScale_新缩放因子;
   scaleReady_缩放已初始化=true;
   return(true);
  }
// 基准像素转物理像素：位置、宽高、间距全部走这里
int UI_Px(const int base_基准像素)//x为倍率转换
  {
   return((int)MathRound(base_基准像素*scale_缩放因子*userScaleFactor_手动缩放因子));//四舍五入
  }
// 基准字号转物理字号：最小兜底为 1，避免归零后文字消失；可由输入参数关闭跟随
int UI_PxFont(const int base_基准字号)
  {
   return((int)MathMax(3,MathRound(base_基准字号*scale_缩放因子*userScaleFactor_手动缩放因子)));//四舍五入
  }

// 登记一个控件：坐标与尺寸在此统一按缩放倍数换算
void UI_Register(const string name_控件名,const int type_类型,const int x_横坐标,const int y_纵坐标,const int w_宽度,const int h_高度)
  {
   if(ctrlCount_控件总数>=PANEL_CTRL_MAX)
      return;
   ctrlName_控件名[ctrlCount_控件总数]=name_控件名;
   ctrlType_控件类型[ctrlCount_控件总数]=type_类型;
   ctrlX_横坐标[ctrlCount_控件总数]=UI_Px(x_横坐标);
   ctrlY_纵坐标[ctrlCount_控件总数]=UI_Px(y_纵坐标);
   ctrlBaseY_展开纵坐标[ctrlCount_控件总数]=UI_Px(y_纵坐标);
   ctrlW_宽度[ctrlCount_控件总数]=UI_Px(w_宽度);
   ctrlH_高度[ctrlCount_控件总数]=UI_Px(h_高度);
   ctrlCount_控件总数++;
  }
// 按类型创建一个图形对象并设置基础属性
void UI_CreateObject(const string name_控件名,const int type_类型,const int x_横坐标,const int y_纵坐标,const int w_宽度,const int h_高度)
  {
   int objType_对象类型=OBJ_LABEL;
   if(type_类型==CTRL_RECT)
      objType_对象类型=OBJ_RECTANGLE_LABEL;
   if(type_类型==CTRL_BUTTON)
      objType_对象类型=OBJ_BUTTON;
   if(type_类型==CTRL_EDIT)
      objType_对象类型=OBJ_EDIT;
   if(ObjectFind(0,name_控件名)>=0)
      ObjectDelete(0,name_控件名);
   ObjectCreate(0,name_控件名,objType_对象类型,0,0,0);
   ObjectSetInteger(0,name_控件名,OBJPROP_XDISTANCE,x_横坐标);
   ObjectSetInteger(0,name_控件名,OBJPROP_YDISTANCE,y_纵坐标);
   ObjectSetInteger(0,name_控件名,OBJPROP_XSIZE,w_宽度);
   ObjectSetInteger(0,name_控件名,OBJPROP_YSIZE,h_高度);
   ObjectSetInteger(0,name_控件名,OBJPROP_CORNER,CORNER_LEFT_UPPER);
   ObjectSetInteger(0,name_控件名,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,name_控件名,OBJPROP_HIDDEN,true);
   ObjectSetInteger(0,name_控件名,OBJPROP_BACK,false);
   ObjectSetInteger(0,name_控件名,OBJPROP_ZORDER,0);
   if(type_类型==CTRL_RECT)
     {
      ObjectSetInteger(0,name_控件名,OBJPROP_BGCOLOR,PANEL_CLR_BG);
      ObjectSetInteger(0,name_控件名,OBJPROP_BORDER_TYPE,BORDER_FLAT);
      ObjectSetInteger(0,name_控件名,OBJPROP_COLOR,PANEL_CLR_LINE);
     }
   if(type_类型==CTRL_LABEL)
     {
      ObjectSetString(0,name_控件名,OBJPROP_TEXT,"");
      ObjectSetInteger(0,name_控件名,OBJPROP_COLOR,PANEL_CLR_TXT);
      ObjectSetInteger(0,name_控件名,OBJPROP_FONTSIZE,UI_PxFont(UI_FontSize_基准字号));
      ObjectSetString(0,name_控件名,OBJPROP_FONT,PANEL_FONT);
      ObjectSetInteger(0,name_控件名,OBJPROP_ANCHOR,ANCHOR_LEFT_UPPER);
     }
   if(type_类型==CTRL_BUTTON)
     {
      ObjectSetString(0,name_控件名,OBJPROP_TEXT,"");
      ObjectSetInteger(0,name_控件名,OBJPROP_COLOR,PANEL_CLR_TXT);
      ObjectSetInteger(0,name_控件名,OBJPROP_BGCOLOR,PANEL_CLR_NEUTRAL);
      ObjectSetInteger(0,name_控件名,OBJPROP_BORDER_COLOR,PANEL_CLR_LINE);
      ObjectSetInteger(0,name_控件名,OBJPROP_FONTSIZE,UI_PxFont(UI_FontSize_基准字号));
      ObjectSetString(0,name_控件名,OBJPROP_FONT,PANEL_FONT);
     }
   if(type_类型==CTRL_EDIT)
     {
      ObjectSetString(0,name_控件名,OBJPROP_TEXT,"0.10");
      ObjectSetInteger(0,name_控件名,OBJPROP_COLOR,PANEL_CLR_TXT);
      ObjectSetInteger(0,name_控件名,OBJPROP_BGCOLOR,PANEL_CLR_BAR);
      ObjectSetInteger(0,name_控件名,OBJPROP_BORDER_COLOR,PANEL_CLR_LINE);
      ObjectSetInteger(0,name_控件名,OBJPROP_FONTSIZE,UI_PxFont(UI_FontSize_基准字号));
      ObjectSetString(0,name_控件名,OBJPROP_FONT,PANEL_FONT);
      ObjectSetInteger(0,name_控件名,OBJPROP_ALIGN,ALIGN_CENTER);
     }
  }
// 一次性创建整块面板：位置全部由行高与行号推导，改布局只改这里
void UI_Build()
  {
   ctrlCount_控件总数=0;
   barX_标题栏横坐标=UI_Px(PANEL_X);
   barY_标题栏纵坐标=UI_Px(PANEL_Y);
   barW_标题栏宽度=UI_Px(PANEL_W);
   barH_标题栏高度=UI_Px(PANEL_TITLE_H);
   int x_左=PANEL_X;
   int y_上=PANEL_Y;
   int row_行高=PANEL_ROW_H;
   int y_首行=y_上+PANEL_TITLE_H+6;
   int y_按钮行=y_首行+row_行高*5;
   int y_持仓行=y_按钮行+32;
   int y_风险行=y_持仓行+row_行高;
   int y_日志行=y_风险行+row_行高+8;
   UI_Register(CTRL_BG,CTRL_RECT,x_左,y_上,PANEL_W,PANEL_H);
   UI_Register(CTRL_BAR,CTRL_RECT,x_左,y_上,PANEL_W,PANEL_TITLE_H);
   UI_Register(CTRL_TITLE,CTRL_LABEL,x_左+10,y_上+0,180,20);
   UI_Register(CTRL_ROLL,CTRL_BUTTON,x_左+PANEL_W-34,y_上+4,26,20);
   UI_Register(CTRL_SYMBOL,CTRL_LABEL,x_左+10,y_首行,200,18);
   UI_Register(CTRL_EQUITY,CTRL_LABEL,x_左+10,y_首行+row_行高,380,18);
   UI_Register(CTRL_SIGNAL,CTRL_LABEL,x_左+10,y_首行+row_行高*2,200,18);
   UI_Register(CTRL_STRENGTH,CTRL_LABEL,x_左+10,y_首行+row_行高*3,200,18);
   UI_Register(CTRL_LOTS_LABEL,CTRL_LABEL,x_左+10,y_首行+row_行高*4,60,18);
   UI_Register(CTRL_LOTS_EDIT,CTRL_EDIT,x_左+70,y_首行+row_行高*4+4,70,18);
   UI_Register(CTRL_BTN_BUY,CTRL_BUTTON,x_左+10,y_按钮行,80,24);
   UI_Register(CTRL_BTN_SELL,CTRL_BUTTON,x_左+100,y_按钮行,80,24);
   UI_Register(CTRL_BTN_CLOSE,CTRL_BUTTON,x_左+190,y_按钮行,100,24);
   UI_Register(CTRL_POS,CTRL_LABEL,x_左+10,y_持仓行,380,18);
   UI_Register(CTRL_RISK,CTRL_LABEL,x_左+10,y_风险行,380,18);
   UI_Register(CTRL_LOG1,CTRL_LABEL,x_左+10,y_日志行,380,16);
   UI_Register(CTRL_LOG2,CTRL_LABEL,x_左+10,y_日志行+row_行高,380,16);
   UI_Register(CTRL_LOG3,CTRL_LABEL,x_左+10,y_日志行+row_行高*2,380,16);
   UI_Register(CTRL_LOG4,CTRL_LABEL,x_左+10,y_日志行+row_行高*3,380,16);
   for(int i_序号=0;i_序号<ctrlCount_控件总数;i_序号++)
      UI_CreateObject(ctrlName_控件名[i_序号],ctrlType_控件类型[i_序号],ctrlX_横坐标[i_序号],ctrlY_纵坐标[i_序号],ctrlW_宽度[i_序号],ctrlH_高度[i_序号]);
   UI_SetText(CTRL_TITLE,"高级量化面板");
   UI_SetText(CTRL_ROLL,"—");
   UI_SetText(CTRL_LOTS_LABEL,"手数");
   UI_SetText(CTRL_BTN_BUY,"开多");
   UI_SetText(CTRL_BTN_SELL,"开空");
   UI_SetText(CTRL_BTN_CLOSE,"全平");
   UI_SetColor(CTRL_BTN_BUY,PANEL_CLR_BUY);
   UI_SetColor(CTRL_BTN_SELL,PANEL_CLR_SELL);
   UI_SetColor(CTRL_ROLL,PANEL_CLR_BAR);
   ObjectSetInteger(0,CTRL_TITLE,OBJPROP_FONTSIZE,UI_PxFont(UI_TitleFontSize_标题字号));
  }
// 写文字：先比较再写，值没变不调用，避免无谓重绘
void UI_SetText(const string name_控件名,const string text_文本)
  {
   if(ObjectFind(0,name_控件名)<0)
      return;
   if(ObjectGetString(0,name_控件名,OBJPROP_TEXT)!=text_文本)
      ObjectSetString(0,name_控件名,OBJPROP_TEXT,text_文本);
  }
// 写颜色：同样先比较再写
void UI_SetColor(const string name_控件名,const color clr_颜色)
  {
   if(ObjectFind(0,name_控件名)<0)
      return;
   if(ObjectGetInteger(0,name_控件名,OBJPROP_BGCOLOR)!=(int)clr_颜色)
      ObjectSetInteger(0,name_控件名,OBJPROP_BGCOLOR,clr_颜色);
  }
// 写文字颜色：用于信号提示变色
void UI_SetTextColor(const string name_控件名,const color clr_颜色)
  {
   if(ObjectFind(0,name_控件名)<0)
      return;
   if(ObjectGetInteger(0,name_控件名,OBJPROP_COLOR)!=(int)clr_颜色)
      ObjectSetInteger(0,name_控件名,OBJPROP_COLOR,clr_颜色);
  }
// 整体平移面板：拖动时对全部控件做同样位移
void UI_MoveAll(const int dx_横向位移,const int dy_纵向位移)
  {
   for(int i_序号=0;i_序号<ctrlCount_控件总数;i_序号++)
     {
      int newX_新横坐标=ctrlX_横坐标[i_序号]+dx_横向位移;
      int newY_新纵坐标=ctrlY_纵坐标[i_序号]+dy_纵向位移;
      ctrlX_横坐标[i_序号]=newX_新横坐标;
      ctrlY_纵坐标[i_序号]=newY_新纵坐标;
      ctrlBaseY_展开纵坐标[i_序号]=newY_新纵坐标;
      ObjectSetInteger(0,ctrlName_控件名[i_序号],OBJPROP_XDISTANCE,newX_新横坐标);
      ObjectSetInteger(0,ctrlName_控件名[i_序号],OBJPROP_YDISTANCE,newY_新纵坐标);
     }
   barX_标题栏横坐标+=dx_横向位移;
   barY_标题栏纵坐标+=dy_纵向位移;
  }
// 折叠与展开：只改纵向位置，不销毁对象
void UI_RollToggle()
  {
   isRolled_是否折叠=!isRolled_是否折叠;
   for(int i_序号=0;i_序号<ctrlCount_控件总数;i_序号++)
     {
      if(ctrlName_控件名[i_序号]==CTRL_BG)
         continue;
      if(ctrlName_控件名[i_序号]==CTRL_BAR)
         continue;
      if(ctrlName_控件名[i_序号]==CTRL_TITLE)
         continue;
      if(ctrlName_控件名[i_序号]==CTRL_ROLL)
         continue;
      int y_目标纵坐标=ctrlBaseY_展开纵坐标[i_序号];
      if(isRolled_是否折叠)
         y_目标纵坐标=ctrlBaseY_展开纵坐标[i_序号]-9999;
      ObjectSetInteger(0,ctrlName_控件名[i_序号],OBJPROP_YDISTANCE,y_目标纵坐标);
     }
   int bgH_背景高度=UI_Px(PANEL_H);
   if(isRolled_是否折叠)
      bgH_背景高度=UI_Px(PANEL_TITLE_H);
   ObjectSetInteger(0,CTRL_BG,OBJPROP_YSIZE,bgH_背景高度);
   UI_SetText(CTRL_ROLL,isRolled_是否折叠?"+":"—");
  }
// 事件入口：只产出命令，不执行交易
void UI_OnEvent(const int id,const long &lparam,const double &dparam,const string &sparam)
  {
   if(id==CHARTEVENT_OBJECT_CLICK)
     {
      ObjectSetInteger(0,sparam,OBJPROP_STATE,false);
      if(sparam==CTRL_BTN_BUY)
         pendingCmd_待处理命令=CMD_BTN_BUY;
      if(sparam==CTRL_BTN_SELL)
         pendingCmd_待处理命令=CMD_BTN_SELL;
      if(sparam==CTRL_BTN_CLOSE)
         pendingCmd_待处理命令=CMD_BTN_CLOSE;
      if(sparam==CTRL_ROLL)
         pendingCmd_待处理命令=CMD_BTN_ROLL;
      return;
     }
   if(id==CHARTEVENT_MOUSE_MOVE)
     {
      int mouseX_鼠标横坐标=(int)lparam;
      int mouseY_鼠标纵坐标=(int)dparam;
      bool pressed_左键按下=(sparam=="1");
      if(pressed_左键按下)
        {
         if(!isDragging_是否拖动中)
           {
            if(mouseX_鼠标横坐标>=barX_标题栏横坐标 && mouseX_鼠标横坐标<=barX_标题栏横坐标+barW_标题栏宽度
               && mouseY_鼠标纵坐标>=barY_标题栏纵坐标 && mouseY_鼠标纵坐标<=barY_标题栏纵坐标+barH_标题栏高度)
              {
               isDragging_是否拖动中=true;
               dragLastX_拖动上次横坐标=mouseX_鼠标横坐标;
               dragLastY_拖动上次纵坐标=mouseY_鼠标纵坐标;
               ChartSetInteger(0,CHART_MOUSE_SCROLL,false);
              }
           }
         else
           {
            int dx_横向位移=mouseX_鼠标横坐标-dragLastX_拖动上次横坐标;
            int dy_纵向位移=mouseY_鼠标纵坐标-dragLastY_拖动上次纵坐标;
            if(dx_横向位移!=0 || dy_纵向位移!=0)
               UI_MoveAll(dx_横向位移,dy_纵向位移);
            dragLastX_拖动上次横坐标=mouseX_鼠标横坐标;
            dragLastY_拖动上次纵坐标=mouseY_鼠标纵坐标;
           }
        }
      else
        {
         if(isDragging_是否拖动中)
           {
            isDragging_是否拖动中=false;
            ChartSetInteger(0,CHART_MOUSE_SCROLL,true);
           }
        }
      return;
     }
  }
// 删除全部面板对象
void UI_Destroy()
  {
   ObjectsDeleteAll(0,"pnl_");
   ctrlCount_控件总数=0;
   isRolled_是否折叠=false;
   isDragging_是否拖动中=false;
  }
#endif
// 文件结束：EA_UI
