/*
 * Copyright (c) 2019 by Yann39.
 *
 * This file is part of CCTeam application.
 *
 * CCTeam is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * CCTeam is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with CCTeam. If not, see <http://www.gnu.org/licenses/>.
 */

import 'package:cached_network_image/cached_network_image.dart';
import 'package:ccteam/providers/login_provider.dart';
import 'package:ccteam/providers/photo_provider.dart';
import 'package:ccteam/ui/main/main_action_menu.dart';
import 'package:ccteam/ui/main/main_drawer.dart';
import 'package:ccteam/utils/app_environment.dart';
import 'package:ccteam/utils/custom_decorations.dart';
import 'package:ccteam/utils/strings.dart';
import 'package:ccteam/widgets/loading_content.dart';
import 'package:ccteam/widgets/restricted_content.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class Galleries extends StatelessWidget {

  Widget build(BuildContext context) {
    final _photoProvider = Provider.of<PhotoProvider>(context, listen: true);
    final _loginProvider = Provider.of<LoginProvider>(context, listen: false);

    return Scaffold(
      appBar: AppBar(
        title: Text(AppString.galleries),
        actions: <Widget>[MainActionMenu()],
      ),
      drawer: MainDrawer(),
      body:
          !_loginProvider.canView
              ? Container(
                decoration: CustomDecorations.mainContent,
                child: RestrictedContent(),
              )
              // the demo never shows the real club photos, only those of its own album when this build knows it
              : !AppEnvironment.hasGalleries
              ? Container(
                decoration: CustomDecorations.mainContent,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Icon(Icons.photo_library_outlined, size: 80, color: Colors.orange[800]),
                        SizedBox(height: 24),
                        Text(
                          AppString.demoGalleriesNotAvailable,
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 18, color: Colors.black87, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                ),
              )
              : Container(
                decoration: CustomDecorations.mainContent,
                padding: EdgeInsets.all(4.0),
                child: LoadingContent(
                  loadingStatus: _photoProvider.loadingStatus,
                  defaultText: AppString.photosNotFound,
                  emptyText: AppString.photosNotFound,
                  child: GridView.builder(
                    padding: EdgeInsets.all(4.0),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount:
                          MediaQuery.of(context).orientation ==
                                  Orientation.portrait
                              ? 2
                              : 3,
                      crossAxisSpacing: 4,
                      mainAxisSpacing: 4,
                      childAspectRatio: 1.3,
                    ),
                    itemCount: _photoProvider.galleries.length,
                    itemBuilder:
                        (BuildContext context, int index) => InkWell(
                          onTap: () {
                            _photoProvider.fetchPhotosFromGallery(
                              _photoProvider.galleries[index].id!,
                            );
                            Navigator.pushNamed(
                              context,
                              "/gallery",
                              arguments: _photoProvider.galleries[index].title,
                            );
                          },
                          child: Stack(
                            fit: StackFit.expand,
                            alignment: Alignment.bottomCenter,
                            children: [
                              _photoProvider.galleries[index].photos!.length > 1
                                  ? Column(
                                    children: <Widget>[
                                      Expanded(
                                        child: Row(
                                          children: <Widget>[
                                            Expanded(
                                              child: Container(
                                                decoration:
                                                    _photoProvider
                                                                .galleries[index]
                                                                .photos!
                                                                .length >
                                                            0
                                                        ? BoxDecoration(
                                                          image: DecorationImage(
                                                            image: CachedNetworkImageProvider(
                                                              _photoProvider
                                                                  .galleries[index]
                                                                  .photos![0]
                                                                  .link!,
                                                            ),
                                                            fit: BoxFit.cover,
                                                          ),
                                                        )
                                                        : BoxDecoration(),
                                              ),
                                            ),
                                            SizedBox(width: 2),
                                            Expanded(
                                              child: Container(
                                                decoration:
                                                    _photoProvider
                                                                .galleries[index]
                                                                .photos!
                                                                .length >
                                                            1
                                                        ? BoxDecoration(
                                                          image: DecorationImage(
                                                            image: CachedNetworkImageProvider(
                                                              _photoProvider
                                                                  .galleries[index]
                                                                  .photos![1]
                                                                  .link!,
                                                            ),
                                                            fit: BoxFit.cover,
                                                          ),
                                                        )
                                                        : BoxDecoration(),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      SizedBox(height: 2),
                                      Expanded(
                                        child: Row(
                                          children: <Widget>[
                                            Expanded(
                                              child: Container(
                                                decoration:
                                                    _photoProvider
                                                                .galleries[index]
                                                                .photos!
                                                                .length >
                                                            2
                                                        ? BoxDecoration(
                                                          image: DecorationImage(
                                                            image: CachedNetworkImageProvider(
                                                              _photoProvider
                                                                  .galleries[index]
                                                                  .photos![2]
                                                                  .link!,
                                                            ),
                                                            fit: BoxFit.cover,
                                                          ),
                                                        )
                                                        : BoxDecoration(),
                                              ),
                                            ),
                                            SizedBox(width: 2),
                                            Expanded(
                                              child: Container(
                                                decoration:
                                                    _photoProvider
                                                                .galleries[index]
                                                                .photos!
                                                                .length >
                                                            3
                                                        ? BoxDecoration(
                                                          image: DecorationImage(
                                                            image: CachedNetworkImageProvider(
                                                              _photoProvider
                                                                  .galleries[index]
                                                                  .photos![3]
                                                                  .link!,
                                                            ),
                                                            fit: BoxFit.cover,
                                                          ),
                                                        )
                                                        : BoxDecoration(),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  )
                                  : Container(
                                    decoration:
                                        _photoProvider
                                                    .galleries[index]
                                                    .photos!
                                                    .length >
                                                0
                                            ? BoxDecoration(
                                              image: DecorationImage(
                                                image:
                                                    CachedNetworkImageProvider(
                                                      _photoProvider
                                                          .galleries[index]
                                                          .photos![0]
                                                          .link!,
                                                    ),
                                                fit: BoxFit.cover,
                                              ),
                                            )
                                            : BoxDecoration(),
                                  ),
                              Positioned(
                                bottom: 0,
                                left: 0,
                                right: 0,
                                child: Container(
                                  height: 20.0,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.rectangle,
                                    color: Colors.black.withAlpha(128),
                                  ),
                                  child: Text(
                                    _photoProvider.galleries[index].title!,
                                    softWrap: false,
                                    style: TextStyle(color: Colors.white),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                  ),
                ),
              ),
    );
  }
}
