import { ThemeItem } from "common/src/main/ets/http/ApiModel";
import { BookInfoModel } from "./BookInfo";

//绘本主题分类
@ObservedV2
export class BookThemeCategory {
  themeId: number=0;
  themeTitle: string = '';
  themeIcon: ResourceStr | undefined;
  themeCover: ResourceStr | undefined;
  @Trace bookList: BookInfoModel[] = []

  static parseFromThemeItem(item:ThemeItem): BookThemeCategory {
    let bookTheme = new BookThemeCategory()
    bookTheme.themeId = item.themeId
    bookTheme.themeTitle = item.name
    bookTheme.themeCover = item.cover

    return bookTheme
  }
}
