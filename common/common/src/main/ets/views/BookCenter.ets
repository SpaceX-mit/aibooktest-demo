import { ENUMS, VIEWS } from 'common';
import { BookInfoModel } from '../models';
import { uiObserver } from '@kit.ArkUI';
import { EVENT_ID, NAV_PATH } from '../enums';
import emitter from '@ohos.events.emitter';
const FULL_SCREEN:string = "100%"

@Entry
@ComponentV2
export struct BookCenter {
  @Local currentIndex: number = 0
  @Local searchModel: boolean = false
  @Consumer('navPathStack') navPathStack: NavPathStack = new NavPathStack();
  @Local showSearchResult: boolean = false
  @Local inputSearchText: string = ''
  @Local searchResultBooks: BookInfoModel[] = []
  private event: emitter.InnerEvent = { eventId: EVENT_ID.BOOK_CENTER_LOTTIE_EVENT, priority: emitter.EventPriority.IMMEDIATE };

  private navDestinationUpdateCallback: (info: NavDestinationInfo) => void = (info: NavDestinationInfo) => {
    if (info.name === NAV_PATH.BOOK_CENTER) {
      if (info.state === uiObserver.NavDestinationState.ON_SHOWN) {
        emitter.emit(this.event, { data: { eventType: 'resume' } });
      } else if (info.state === uiObserver.NavDestinationState.ON_WILL_HIDE) {
        emitter.emit(this.event, { data: { eventType: 'pause' } });
      }
    }
  }

  aboutToAppear(): void {
    this.currentIndex = this.navPathStack.getParamByName(ENUMS.NAV_PATH.BOOK_CENTER)[0] as number
    uiObserver.on('navDestinationUpdate', this.navDestinationUpdateCallback);
    AppStorage.setOrCreate('navPathStack', this.navPathStack);
  }

  aboutToDisappear(): void {
    uiObserver.off('navDestinationUpdate', this.navDestinationUpdateCallback)
  }


  build() {
    NavDestination() {
      Stack({ alignContent: Alignment.Top }) {
        VIEWS.PictureBookParadiseView();
      }
      .width(FULL_SCREEN)
      .height(FULL_SCREEN)
      .backgroundColor('#004A3D')
      .backgroundImage($r('app.media.book_center_bg'))
      .backgroundImageSize(ImageSize.FILL)
    }
    .hideTitleBar(true)
  }

  pageTransition() {
    PageTransitionEnter({ type: RouteType.None, duration: 0 })
    PageTransitionExit({ type: RouteType.None, duration: 0 })
  }
}