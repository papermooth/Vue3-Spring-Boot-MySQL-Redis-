package com.example.vue3springboot.service;

import com.example.vue3springboot.entity.User;
import java.util.List;
import java.util.Optional;

public interface UserService {

    /**
     * 获取所有用户
     * @return 用户列表
     */
    List<User> getAllUsers();

    /**
     * 根据ID获取用户
     * @param id 用户ID
     * @return 用户对象
     */
    Optional<User> getUserById(Long id);

    /**
     * 保存用户
     * @param user 用户对象
     * @return 保存后的用户对象
     */
    User saveUser(User user);

    /**
     * 更新用户
     * @param id 用户ID
     * @param user 用户对象
     * @return 更新后的用户对象
     */
    User updateUser(Long id, User user);

    /**
     * 删除用户
     * @param id 用户ID
     */
    void deleteUser(Long id);

    /**
     * 根据用户名查找用户
     * @param username 用户名
     * @return 用户对象
     */
    User findByUsername(String username);

    /**
     * 检查用户名是否存在
     * @param username 用户名
     * @return 是否存在
     */
    boolean existsByUsername(String username);
}