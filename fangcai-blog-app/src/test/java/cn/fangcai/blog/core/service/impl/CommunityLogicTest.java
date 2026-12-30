package cn.fangcai.blog.core.service.impl;

import cn.fangcai.blog.controller.CommunityController;
import cn.fangcai.blog.controller.admin.CommunityAdminController;
import cn.fangcai.blog.core.model.req.community.CommunityReq;
import cn.fangcai.blog.uitls.MediaMarkdown;
import cn.fangcai.blog.uitls.MediaStorage;
import cn.fangcai.blog.uitls.MediaUploadLimits;
import cn.fangcai.blog.uitls.MindMapTree;
import cn.fangcai.blog.uitls.MindMapTree.Node;
import cn.fangcai.blog.uitls.PlainText;
import cn.fangcai.common.model.exception.FcBusinessException;
import cn.fangcai.starter.auth.ano.FcCheckAuth;
import cn.fangcai.starter.auth.ano.FcNotCheckLogin;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.io.TempDir;
import org.springframework.core.annotation.AnnotatedElementUtils;
import org.springframework.web.bind.annotation.RequestMapping;

import javax.imageio.ImageIO;
import java.awt.image.BufferedImage;
import java.io.ByteArrayOutputStream;
import java.lang.reflect.Field;
import java.lang.reflect.Method;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Arrays;
import java.util.Collections;
import java.util.List;
import java.util.stream.Stream;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class CommunityLogicTest {

    @TempDir
    Path dir;

    @Test
    void commentsArePlainText() {
        assertThat(CommunityService.checkContent("  a < b && List<String>\r\n\u0000好  ", 100)).isEqualTo("a < b && List<String>\n好");
        for (String bad : List.of("<script>alert(1)</script>", "<IMG src=x onerror=alert(1)>",
                "<div onmouseover=alert(1)>x</div>", "<a href=\"javascript:alert(1)\">x</a>", "<svg/onload=alert(1)>", "  \u0007 ")) {
            assertThatThrownBy(() -> CommunityService.checkContent(bad, 100)).isInstanceOf(FcBusinessException.class);
        }
        assertThatThrownBy(() -> CommunityService.checkContent("12345", 4)).isInstanceOf(FcBusinessException.class);
        assertThat(PlainText.abbreviate("ab😀cd", 4)).isEqualTo("ab…");
    }

    @Test
    void frontendRendersUserContentAsText() throws Exception {
        Path views = Path.of("../fangcai-blog-ui/src/views");
        try (Stream<Path> files = Stream.concat(Files.list(views.resolve("community")), Stream.of(
                "AdminComment", "AdminSiteConfig", "AdminMedia", "AdminKnowledgeCategory").map(n -> views.resolve("admin/" + n + ".vue")))) {
            for (Path f : files.toList()) {
                assertThat(Files.readString(f)).as(f.toString())
                        .doesNotContain("v-html", "innerHTML", "dangerouslyUseHTMLString", "MarkdownView", "MdPreview");
            }
        }
    }

    @Test
    void messageLinksStayOnSite() {
        assertThat(MessageService.safeLink("/user-profile?tab=comments")).isEqualTo("/user-profile?tab=comments");
        for (String bad : List.of("//evil.test", "https://evil.test", "javascript:alert(1)", "/\\evil.test")) {
            assertThat(MessageService.safeLink(bad)).isEmpty();
        }
    }

    @Test
    void levelsAndConfig() {
        assertThat(PointsService.levelIndex(0)).isZero();
        assertThat(PointsService.levelIndex(49)).isZero();
        assertThat(PointsService.levelIndex(50)).isEqualTo(1);
        assertThat(PointsService.levelIndex(99999)).isEqualTo(PointsService.LEVEL_NAMES.length - 1);
        assertThat(SiteConfigService.Item.POINTS_CHECKIN.normalize(" 08 ")).isEqualTo("8");
        assertThatThrownBy(() -> SiteConfigService.Item.POINTS_CHECKIN.normalize("-1")).isInstanceOf(FcBusinessException.class);
        assertThatThrownBy(() -> SiteConfigService.Item.COMMENT_ENABLED.normalize("yes")).isInstanceOf(FcBusinessException.class);
        for (SiteConfigService.Item item : SiteConfigService.Item.values()) {
            assertThat(item.normalize(item.def)).isEqualTo(item.def);
        }
    }

    @Test
    void mindMapLimits() {
        MindMapTree.Checked ok = MindMapTree.check(new Node(" 根 ", true, List.of(new Node("子", true, null))));
        assertThat(ok.count()).isEqualTo(2);
        assertThat(MindMapTree.parse(ok.json())).isEqualTo(ok.root());
        assertThat(ok.root().children().get(0).collapsed()).isFalse();

        Node deep = new Node("x", false, List.of());
        for (int i = 0; i < MindMapTree.MAX_DEPTH; i++) {
            deep = new Node("x", false, List.of(deep));
        }
        Node tooDeep = deep;
        Node tooWide = new Node("x", false, Collections.nCopies(MindMapTree.MAX_NODES, new Node("y", false, null)));
        for (Node bad : List.of(tooDeep, tooWide, new Node(" ", false, null))) {
            assertThatThrownBy(() -> MindMapTree.check(bad)).isInstanceOf(FcBusinessException.class);
        }
    }

    @Test
    void mediaTypeSizeAndPath() throws Exception {
        ByteArrayOutputStream out = new ByteArrayOutputStream();
        ImageIO.write(new BufferedImage(4, 4, BufferedImage.TYPE_INT_RGB), "png", out);
        byte[] png = out.toByteArray();
        byte[] html = "<html><script>alert(1)</script></html>".getBytes(StandardCharsets.UTF_8);

        long fileMax = 5L * 1024 * 1024;
        long videoMax = 20L * 1024 * 1024;
        assertThat(MediaStorage.detect("a.PNG", "image/png", png, fileMax, videoMax)).isEqualTo(MediaStorage.Kind.PNG);
        assertThat(MediaStorage.displayName("../../etc/a.png")).isEqualTo("a.png");
        assertThat(MediaStorage.displayName("C:\\tmp\\b.png")).isEqualTo("b.png");
        assertThatThrownBy(() -> MediaStorage.detect("a.svg", "image/svg+xml", html, fileMax, videoMax)).isInstanceOf(FcBusinessException.class);
        assertThatThrownBy(() -> MediaStorage.detect("a.png", "image/png", html, fileMax, videoMax)).isInstanceOf(FcBusinessException.class);
        assertThatThrownBy(() -> MediaStorage.detect("a.jpg", "image/jpeg", png, fileMax, videoMax)).isInstanceOf(FcBusinessException.class);
        assertThatThrownBy(() -> MediaStorage.detect("a.png", "text/html", png, fileMax, videoMax)).isInstanceOf(FcBusinessException.class);
        assertThatThrownBy(() -> MediaStorage.detect("a.png", "image/png", Arrays.copyOf(png, 12), fileMax, videoMax)).isInstanceOf(FcBusinessException.class);
        assertThatThrownBy(() -> MediaStorage.checkSize(videoMax + 1, videoMax, "文件不能超过 " + MediaUploadLimits.label(videoMax)))
                .isInstanceOf(FcBusinessException.class);
        assertThatThrownBy(() -> MediaStorage.detect("a.PNG", "image/png", png, png.length - 1L, videoMax))
                .isInstanceOf(FcBusinessException.class)
                .hasMessageContaining(MediaUploadLimits.label(png.length - 1L));
        byte[] mp4 = new byte[16];
        mp4[4] = 'f';
        mp4[5] = 't';
        mp4[6] = 'y';
        mp4[7] = 'p';
        assertThat(MediaStorage.detect("clip.mp4", "video/mp4", mp4, fileMax, videoMax)).isEqualTo(MediaStorage.Kind.MP4);
        assertThatThrownBy(() -> MediaStorage.checkSize(0, videoMax, "文件不能超过 " + MediaUploadLimits.label(videoMax)))
                .isInstanceOf(FcBusinessException.class);

        MediaStorage storage = new MediaStorage(dir.resolve("store").toString());
        String name = storage.save(MediaStorage.Kind.PNG, png);
        assertThat(storage.find(name)).isNotNull();
        Path outside = Files.write(dir.resolve("0".repeat(32) + ".png"), png);
        assertThat(storage.find("../" + outside.getFileName())).isNull();
        assertThat(storage.find(outside.toString())).isNull();
        Files.createSymbolicLink(dir.resolve("store").resolve(outside.getFileName()), outside);
        assertThat(storage.find(outside.getFileName().toString())).isNull();
        storage.delete(name);
        assertThat(storage.find(name)).isNull();
    }

    @Test
    void markdownKeepsUploadedFileNames() {
        String md = "![图](/api/community/public/media/aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa.png)\n"
                + "[附件](http://127.0.0.1/bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb.pdf)\n"
                + "![视频](/cccccccccccccccccccccccccccccccc.mp4)\n"
                + "![外部](/sample-reader.mp4)";
        assertThat(MediaMarkdown.storedNames(md)).containsExactly(
                "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa.png",
                "bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb.pdf",
                "cccccccccccccccccccccccccccccccc.mp4");
        assertThat(MediaMarkdown.storedNames("")).isEmpty();
    }

    @Test
    void endpointsAreGuarded() throws Exception {
        List<Method> admin = endpoints(CommunityAdminController.class);
        assertThat(admin).isNotEmpty();
        for (String script : List.of("../upgrade/init.sql")) {
            String sql = Files.readString(Path.of(script));
            for (Method m : admin) {
                FcCheckAuth auth = m.getAnnotation(FcCheckAuth.class);
                assertThat(auth).as(m.getName()).isNotNull();
                for (String code : auth.values()) {
                    assertThat(sql).contains("'" + code + "'");
                }
            }
        }
        for (Class<?> c : List.of(CommunityController.class, CommunityAdminController.class)) {
            assertThat(c.isAnnotationPresent(FcNotCheckLogin.class)).isFalse();
            assertThat(endpoints(c)).isNotEmpty().noneMatch(m -> m.isAnnotationPresent(FcNotCheckLogin.class));
        }
        for (Class<?> c : CommunityReq.class.getDeclaredClasses()) {
            assertThat(Arrays.stream(c.getDeclaredFields()).map(Field::getName)).doesNotContain("userId", "points");
        }
        assertThat(Arrays.stream(CommunityController.class.getDeclaredMethods())
                .filter(m -> m.getName().equals("checkin")).findFirst().orElseThrow().getParameterCount()).isZero();
    }

    private static List<Method> endpoints(Class<?> c) {
        return Arrays.stream(c.getDeclaredMethods())
                .filter(m -> AnnotatedElementUtils.hasAnnotation(m, RequestMapping.class)).toList();
    }
}
