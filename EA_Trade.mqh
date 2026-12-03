// 执行层：负责把指令变成订单，并给出风控手数
#ifndef __EA_TRADE_MQH__
#define __EA_TRADE_MQH__
#include "EA_Defines.mqh"
// 按风险百分比反算手数：止损点数与每点价值都由调用方给出
double Exec_CalcLots(const double stopPoints_止损点数,const double riskPct_风险百分比)
  {
   if(stopPoints_止损点数<=0 || riskPct_风险百分比<=0)
      return(0);
   double riskMoney_风险金额 = AccountEquity()*riskPct_风险百分比/100.0;
   double tickValue_每点价值 = MarketInfo(Symbol(),MODE_TICKVALUE);
   if(tickValue_每点价值<=0)
      return(0);
   double rawLots_原始手数 = riskMoney_风险金额/(stopPoints_止损点数*tickValue_每点价值);
   double step_手数步长 = MarketInfo(Symbol(),MODE_LOTSTEP);
   double minLot_最小手数 = MarketInfo(Symbol(),MODE_MINLOT);
   double maxLot_最大手数 = MarketInfo(Symbol(),MODE_MAXLOT);
   if(step_手数步长<=0)
      step_手数步长=0.01;
   rawLots_原始手数=MathFloor(rawLots_原始手数/step_手数步长)*step_手数步长;
   if(rawLots_原始手数<minLot_最小手数)
      rawLots_原始手数=minLot_最小手数;
   if(rawLots_原始手数>maxLot_最大手数)
      rawLots_原始手数=maxLot_最大手数;
   return(NormalizeDouble(rawLots_原始手数,2));
  }
// 计算当前波动下的止损点数：以 ATR 倍数给出
double Exec_StopPoints()
  {
   double atrValue_当前波动 = iATR(Symbol(),0,14,1);
   if(atrValue_当前波动<=0)
      return(0);
   return(atrValue_当前波动*2.0/Point);
  }
// 开仓：入参为方向与手数，止损止盈按 ATR 计算
bool Exec_Open(const int cmd_开仓方向,const double lots_手数)
  {
   if(lots_手数<=0)
      return(false);
   double price_当前价 = (cmd_开仓方向==OP_BUY)?Ask:Bid;
   double slPoints_止损点数 = Exec_StopPoints();
   if(slPoints_止损点数<=0)
      slPoints_止损点数=20;
   double distance_止损距离 = slPoints_止损点数*Point;
   double sl_止损价 = 0;
   double tp_止盈价 = 0;
   if(cmd_开仓方向==OP_BUY)
     {
      sl_止损价=price_当前价-distance_止损距离;
      tp_止盈价=price_当前价+distance_止损距离*2.0;
     }
   else
     {
      sl_止损价=price_当前价+distance_止损距离;
      tp_止盈价=price_当前价-distance_止损距离*2.0;
     }
   int ticket_订单号 = OrderSend(Symbol(),cmd_开仓方向,lots_手数,price_当前价,PANEL_SLIPPAGE,sl_止损价,tp_止盈价,"高级量化面板",PANEL_MAGIC,0,clrNONE);
   if(ticket_订单号<0)
      return(false);
   return(true);
  }
// 全部平仓：只平本 EA 魔数下的持仓
void Exec_CloseAll()
  {
   for(int i_序号=OrdersTotal()-1;i_序号>=0;i_序号--)
     {
      if(!OrderSelect(i_序号,SELECT_BY_POS,MODE_TRADES))
         continue;
      if(OrderMagicNumber()!=PANEL_MAGIC)
         continue;
      if(OrderSymbol()!=Symbol())
         continue;
      if(OrderType()==OP_BUY)
        {
         bool doneBuy_平多结果=OrderClose(OrderTicket(),OrderLots(),Bid,PANEL_SLIPPAGE,clrNONE);
        }
      if(OrderType()==OP_SELL)
        {
         bool doneSell_平空结果=OrderClose(OrderTicket(),OrderLots(),Ask,PANEL_SLIPPAGE,clrNONE);
        }
     }
  }
// 统计本 EA 的持仓笔数
int Exec_CountPositions()
  {
   int total_笔数 = 0;
   for(int i_序号=OrdersTotal()-1;i_序号>=0;i_序号--)
     {
      if(!OrderSelect(i_序号,SELECT_BY_POS,MODE_TRADES))
         continue;
      if(OrderMagicNumber()==PANEL_MAGIC && OrderSymbol()==Symbol())
         total_笔数++;
     }
   return(total_笔数);
  }
// 统计本 EA 的浮动盈亏
double Exec_FloatingProfit()
  {
   double profit_浮盈 = 0;
   for(int i_序号=OrdersTotal()-1;i_序号>=0;i_序号--)
     {
      if(!OrderSelect(i_序号,SELECT_BY_POS,MODE_TRADES))
         continue;
      if(OrderMagicNumber()==PANEL_MAGIC && OrderSymbol()==Symbol())
         profit_浮盈+=OrderProfit()+OrderSwap()+OrderCommission();
     }
   return(profit_浮盈);
  }
#endif
// 文件结束：EA_Trade
