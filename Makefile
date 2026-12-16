all: theme.stamp

install:

upload: theme.stamp
	tar -zcvf dist.tgz dist/ && \
	ssh meh@dhansak.collabora.co.uk "mkdir -p /home/meh/public_html/hotdoc_bootstrap_theme-0.8.2/" && \
	scp dist.tgz meh@dhansak.collabora.co.uk:/home/meh/public_html/hotdoc_bootstrap_theme-0.8.2/dist.tgz

clean:
	rm -rf dist
	rm -f theme.stamp

SRC_THEME =

SASS = node_modules/.bin/sass --quiet-deps --no-charset --no-source-map --silence-deprecation=import,global-builtin,slash-div,color-functions,if-function --load-path=src/css/stubs $(if $(SASS_INCLUDE_PATH),--load-path=$(SASS_INCLUDE_PATH),)

# Copy individual files

define COPY_template
$(1): $(2)
	@echo "Copying $(2) to $(1)";
	@set -e;
	@mkdir -p $(dir $(1));
	@cp $(2) $(1);
SRC_THEME += $(1)
endef

## Javascript files

SRC_JS = \
	node_modules/jquery/dist/jquery.js \
	node_modules/bootstrap-sass/assets/javascripts/bootstrap.js \
	node_modules/typeahead.js/dist/typeahead.jquery.min.js \
	node_modules/malihu-custom-scrollbar-plugin/jquery.mCustomScrollbar.concat.min.js \
	node_modules/mustache/mustache.min.js \
	node_modules/bootstrap-toc/dist/bootstrap-toc.min.js \
	node_modules/jquery-touchswipe/jquery.touchSwipe.min.js \
	node_modules/anchor-js/anchor.min.js \
	src/js/language_switching.js \
	src/js/lines_around_headings.js \
	src/js/navbar_offset_scroller.js \
	src/js/navigation.js \
	src/js/full-width.js \
	src/js/search.js \
	src/js/tag_filtering.js \
	src/js/utils.js \
	src/js/scrollspy.js \
	src/js/styleswitcher.js \
	$(NULL)

$(foreach js_file,$(SRC_JS),$(eval $(call COPY_template,dist/js/$(notdir $(js_file)),$(js_file))))

SRC_JS_SEARCH = \
	src/js/search/enable_search.css \
	$(NULL)

$(foreach js_file,$(SRC_JS_SEARCH),$(eval $(call COPY_template,dist/js/search/$(notdir $(js_file)),$(js_file))))

$(eval $(call COPY_template,dist/js/compare-versions.js,node_modules/compare-versions/index.js))

## CSS files

SRC_CSS = \
	node_modules/malihu-custom-scrollbar-plugin/jquery.mCustomScrollbar.css \
	node_modules/bootstrap-toc/dist/bootstrap-toc.min.css \
	$(NULL)

$(foreach css_file,$(SRC_CSS),$(eval $(call COPY_template,dist/css/$(notdir $(css_file)),$(css_file))))

SRC_THEME_META = \
	src/theme.json \
	$(NULL)

$(foreach meta_file,$(SRC_THEME_META),$(eval $(call COPY_template,dist/$(notdir $(meta_file)),$(meta_file))))

# Compile sass files

define SASS_template
$(1): $(2) src/css/frontend.scss src/css/sitenav.scss src/css/bootstrapxl.scss src/css/hotdoc-variables.scss $(if $(SASS_INCLUDE_PATH),$(SASS_INCLUDE_PATH)/*,)
	@echo "Compiling $(2) to $(1)";
	@set -e;
	@mkdir -p dist/css;
	@$(SASS) $(2) $(1);
SRC_THEME += $(1)
endef

SRC_SASS = \
	src/css/dark-frontend.scss \
	src/css/light-frontend.scss \
	src/css/dark-sitenav.scss \
	src/css/light-sitenav.scss \
	$(NULL)


$(foreach sass_file,$(SRC_SASS),$(eval $(call SASS_template,dist/css/$(notdir $(basename $(sass_file))).css,$(sass_file))))

# Copy whole directories

define COPY_DIR_template
$(1): $(2)/*
	@echo "Copying directory $(2) to $(1)";
	@set -e;
	@rm -rf $(1);
	@mkdir -p $(dir $(1));
	@cp -r $(2) $(1);
SRC_THEME += $(1)
endef

SRC_DIRS = \
	src/images \
	src/templates \
	$(NULL)

$(foreach src_dir,$(SRC_DIRS),$(eval $(call COPY_DIR_template,dist/$(notdir $(src_dir)),$(src_dir))))

$(eval $(call COPY_DIR_template,dist/fonts,node_modules/bootstrap-sass/assets/fonts/bootstrap))

theme.stamp: $(SRC_THEME)
	touch theme.stamp

check:
	npm test
