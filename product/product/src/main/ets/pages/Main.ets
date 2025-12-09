import { ENUMS, VIEWS } from 'common';
import { router, uiObserver } from '@kit.ArkUI';
import { systemParameter } from '@kit.BasicServicesKit';


class routerParams {
  firstRegister: boolean

  constructor(value: boolean) {
    this.firstRegister = value
  }
}

/**
 * 主页面
 */
@Entry
@ComponentV2
struct Main {
  @Provider('navPathStack') navPathStack: NavPathStack = new NavPathStack();
  @Local mainCurrentIndex: number = 1;
  @Local guideCurrentIndex: number = 0;
  @Local homeMode: boolean = true;
  @Local firstRegister: boolean = false;





  /**
   * 导航路径与页面映射
   * @param name 路径名称
   */
  @Builder
  navDestBuilder(name: string): void {
    if (name === ENUMS.NAV_PATH.BOOK_CENTER) {
      VIEWS.BookCenter()
    } else if (name === ENUMS.NAV_PATH.MARKET_THEME_BOOK_LIST) {
      VIEWS.MarketThemeBookListView()
    }
  }


  /**
   * 弹窗上下文挂载初始化
   */
  async aboutToAppear(): Promise<void> {
    const params: routerParams = router.getParams() as routerParams;
    if (params.firstRegister) {
      this.firstRegister = params.firstRegister;
    }


    systemParameter.setSync('bootevent.launcher.ready', 'true');
  }

  async aboutToDisappear(): Promise<void> {
    uiObserver.off('navDestinationUpdate')
  }

  build() {
    Navigation(this.navPathStack) {
      RelativeContainer() {
        VIEWS.BookCenter()
      }
    }
    .width('100%')
    .height('100%')
    .mode(NavigationMode.Stack)
    .navDestination(this.navDestBuilder)
    .hideToolBar(true)
    .hideTitleBar(true)
  }

  pageTransition() {
    PageTransitionEnter({ type: RouteType.None, duration: 0 })
    PageTransitionExit({ type: RouteType.None, duration: 0 })
  }
}