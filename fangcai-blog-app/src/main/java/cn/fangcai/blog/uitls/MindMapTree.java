package cn.fangcai.blog.uitls;

import cn.fangcai.common.model.enums.FcErrorCodeEnum;
import cn.fangcai.common.model.exception.FcBusinessException;
import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.databind.ObjectMapper;

import java.util.ArrayList;
import java.util.List;

/**
 * 思维导图节点树的校验与序列化。只保存校验后重新生成的 JSON。
 */
public final class MindMapTree {

    public static final int MAX_NODES = 300;
    public static final int MAX_DEPTH = 10;
    public static final int MAX_TEXT = 100;

    private static final ObjectMapper MAPPER = new ObjectMapper();

    public record Node(String text, boolean collapsed, List<Node> children) {
    }

    public record Checked(Node root, int count, String json) {
    }

    private MindMapTree() {
    }

    public static Checked check(Node root) {
        if (root == null) {
            throw bad("思维导图内容不能为空");
        }
        int[] count = {0};
        Node clean = walk(root, 1, count);
        try {
            return new Checked(clean, count[0], MAPPER.writeValueAsString(clean));
        } catch (JsonProcessingException e) {
            throw new IllegalStateException(e);
        }
    }

    public static Node parse(String json) {
        try {
            return MAPPER.readValue(json, Node.class);
        } catch (JsonProcessingException e) {
            throw new IllegalStateException("思维导图数据损坏", e);
        }
    }

    private static Node walk(Node node, int depth, int[] count) {
        if (node == null) {
            throw bad("节点不能为空");
        }
        if (depth > MAX_DEPTH) {
            throw bad("思维导图最多 " + MAX_DEPTH + " 层");
        }
        if (++count[0] > MAX_NODES) {
            throw bad("思维导图最多 " + MAX_NODES + " 个节点");
        }
        String text = PlainText.line(node.text());
        if (text.isEmpty()) {
            throw bad("节点文字不能为空");
        }
        if (text.length() > MAX_TEXT) {
            throw bad("节点文字不能超过 " + MAX_TEXT + " 字");
        }
        List<Node> children = new ArrayList<>();
        if (node.children() != null) {
            for (Node child : node.children()) {
                children.add(walk(child, depth + 1, count));
            }
        }
        return new Node(text, node.collapsed() && !children.isEmpty(), children);
    }

    private static FcBusinessException bad(String msg) {
        return new FcBusinessException(FcErrorCodeEnum.BAD_REQUEST, msg);
    }
}
