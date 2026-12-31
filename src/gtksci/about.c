/* -*-   Encoding: utf-8  -*-  */
/* Nsp
 * Copyright (C) 1998-2017 Jean-Philippe Chancelier Enpc/Cermics
 *
 * This library is free software; you can redistribute it and/or
 * modify it under the terms of the GNU General Public
 * License as published by the Free Software Foundation; either
 * version 2 of the License, or (at your option) any later version.
 *
 * This library is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
 * General Public License for more details.
 *
 * You should have received a copy of the GNU General Public
 * License along with this library; if not, write to the
 * Free Software Foundation, Inc., 59 Temple Place - Suite 330,
 * Boston, MA 02111-1307, USA.
 *
 * activate the about widget
 * jpc@cermics.enpc.fr 
 *--------------------------------------------------------------------------*/

#include <gtk/gtk.h>
#define KEEP_PACKAGE
#include <nsp/nsp.h>
#include <nsp/gtksci.h>
#include "nsp-resources.h"
#include "build-info.h"

const char nsp_build_info[] = NSP_BUILD_INFO;

void create_nsp_about(void)
{
  GdkPixbuf *transparent;
  /* the version label is read as Pango markup: escape the nickname */
  gchar *version = g_markup_escape_text(PACKAGE_VERSION " (" NSP_BUILD_INFO ")", -1);
  
  const gchar *authors[] = {
    "J.-Ph. Chancelier, B. Pinçon",
    "and many more for libraries, interfaces and macros,",
    "especially F. Delebecque",
    NULL
  };

  const gchar *documentors[] = {
    "J.Ph Chancelier, F. Delebecque, Bruno Pinçon",
    "and many more.",
    NULL
  };

  const gchar *license =
    "Nsp is free software; you can redistribute it and/or modify it\n"
    "under the terms of the GNU General Public License as published by\n"
    "the Free Software Foundation; either version 2 of the License, or\n"
    "(at your option) any later version.\n"
    "\n"
    "Nsp is distributed in the hope that it will be useful, but\n"
    "WITHOUT ANY WARRANTY; without even the implied warranty of\n"
    "MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the\n"
    "GNU General Public License for more details.\n"
    "\n"
    "You should have received a copy of the GNU General Public License\n"
    "along with Nsp; see the file COPYING. If not, see\n"
    "<https://www.gnu.org/licenses/>.\n"
    "\n"
    "Some libraries, interfaces and macros have their own copyright\n"
    "holders: see the file AUTHORS and the header of each file.\n";
  
  /* nsp-tumbi.png has a true alpha channel (no color key: a color key
   * leaves white antialiasing pixels on the border in dark themes) */
  transparent = nsp_gtksci_pixbuf("nsp-tumbi.png");
  /* the logo property is a GdkPixbuf in gtk3 and a GdkPaintable in gtk4 */
  gpointer logo = transparent;
#if GTK_CHECK_VERSION(4,0,0)
  if ( transparent != NULL )
    {
      logo = gdk_texture_new_for_pixbuf(transparent);
      g_object_unref (transparent);
    }
#endif
  /* gtk_about_dialog_set_email_hook (activate_email, NULL, NULL); */
  /* gtk_about_dialog_set_url_hook (activate_url, NULL, NULL);*/
  gtk_show_about_dialog (NULL,/*GTK_WINDOW (window),*/
			 "program-name", "Nsp",
			 "version", version,
			 "comments", "Scientific computation software",
			 "copyright", "(C) 1998-2026 Jean-Philippe Chancelier (Enpc/Cermics) and contributors",
			 "license", license,
			 "website", "https://jpc-cermics.github.io/nsp",
			 "authors", authors,
			 "documenters", documentors,
			 "logo", logo,
                         "title", "About Nsp",
			 NULL);

  if ( logo != NULL) g_object_unref (logo);
  g_free (version);
}

/**
 * nsp_gtksci_pixbuf:
 * @name: file name of an image of the gtksci resources
 *   (see nsp-resources.gresource.xml)
 *
 * loads an image compiled in nsp (nsp-resources.c). The resources
 * are registered at the first call.
 *
 * Returns: a new #GdkPixbuf or %NULL
 **/

GdkPixbuf *nsp_gtksci_pixbuf(const char *name)
{
  static gsize registered = 0;
  GError *error = NULL;
  GdkPixbuf *pixbuf;
  gchar *path;
  if ( g_once_init_enter(&registered) )
    {
      nsp_gtksci_register_resource();
      g_once_init_leave(&registered,1);
    }
  path = g_strconcat("/org/nsp/gtksci/",name,NULL);
  pixbuf = gdk_pixbuf_new_from_resource(path,&error);
  if ( pixbuf == NULL )
    {
      g_warning("cannot load resource %s: %s",path,error->message);
      g_error_free(error);
    }
  g_free(path);
  return pixbuf;
}
